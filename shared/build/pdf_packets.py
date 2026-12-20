"""Assemble checked chapter packets without flattening their PDF navigation."""
from pathlib import Path
from urllib.parse import unquote, urlparse
import hashlib
import json
import fitz
import pikepdf as P

HASH=lambda p:hashlib.sha256(Path(p).read_bytes()).hexdigest()

def logical_label(page):
    label=page.get_label()
    # MuPDF exposes the true /P byte string for UTF-16 page labels in brackets.
    # XeLaTeX emits one such UTF-16 number per leaf when \thepage is a calculation.
    if label.upper().startswith('<FEFF') and label.endswith('>'):
        return bytes.fromhex(label[1:-1]).decode('utf-16')
    return label

def assemble(work,parts,first,last,front,title,condense_body=False):
 n=len(parts); names=[f'part-{i:02d}.pdf' for i in range(n)]
 files=[work/f for f in names]; PDFs=[P.Pdf.open(f) for f in files]
 out=P.Pdf.new()
 for d in PDFs:out.pages.extend(d.pages)
 sizes=[len(d.pages) for d in PDFs];starts=[sum(sizes[:i]) for i in range(n)]
 owner=[{p.obj.objgen:j for j,p in enumerate(d.pages)} for d in PDFs]
 assert len(out.pages)==last-first+1+front+1,(sizes,last)
 D=[{} for _ in PDFs]
 for i,d in enumerate(PDFs):
  raw=d.Root.get('/Names')
  if raw is not None and '/Dests' in raw:
   D[i].update(dict(P.NameTree(raw['/Dests']).items()))
  if '/Dests' in d.Root:
   for k,v in d.Root['/Dests'].items():D[i].setdefault(k.lstrip('/'),v)
 def sname(x):
  x=str(x);return x[1:] if x.startswith('/') else x
 def nt(i,s):return f'packet-{i:02d}::{s}'
 def rawarr(x):return x['/D'] if isinstance(x,P.Dictionary) else x
 def arr(i,ar):
  ar=rawarr(ar);assert isinstance(ar,P.Array),repr(ar)
  p0=ar[0]; assert p0.objgen in owner[i],(i,p0.objgen)
  new0=out.pages[starts[i]+owner[i][p0.objgen]].obj
  return P.Array([new0]+[None if v is None else (P.Name(str(v)) if isinstance(v,P.Name) else v) for v in list(ar)[1:]])
 def dest(i,x):
  if isinstance(x,P.Array) or isinstance(x,P.Dictionary):return arr(i,x)
  k=sname(x)
  assert k in D[i],(i,k)
  return P.String(nt(i,k))
 nd=P.NameTree.new(out)
 for i,d in enumerate(D):
  for name,v in d.items():nd[nt(i,name)]=arr(i,v)
 if '/Names' not in out.Root:out.Root['/Names']=P.Dictionary()
 out.Root['/Names']['/Dests']=nd.obj
 out.Root['/PageMode']=P.Name('/UseOutlines')

 rewrite=[]; original_pairs=[]; ann_count=0
 def remref(a):
  f=a.get('/F')
  if isinstance(f,P.Dictionary):f=f.get('/UF') or f['/F']
  t=Path(str(f)).name
  assert t in names,(t,names)
  return names.index(t),a['/D']
 def trans(i,target,src_k):
  a=target.get('/A')
  if a is None:
   if '/Dest' in target:return None,dest(i,target['/Dest'])
   raise ValueError(('Missing destination',i,src_k))
  mode=str(a['/S'])
  if mode=='/GoTo':return ('/A',dest(i,a['/D']))
  if mode=='/GoToR':
   j,kk=remref(a);d0=dest(j,kk)
   if isinstance(d0,P.String):
    dd=rawarr(D[j][sname(kk)])
    pg1=starts[j]+owner[j][dd[0].objgen]
   else:
    dd=rawarr(kk);pg1=starts[j]+owner[j][dd[0].objgen]
   rewrite.append({'from':src_k,'to':pg1,'name':str(d0),'remote_file_removed':names[j]})
   return ('/A',d0)
  if mode=='/URI':
   u=urlparse(str(a['/URI']))
   nm=Path(u.path).name
   if not u.scheme and nm in names:
    j=names.index(nm); kk=unquote(u.fragment.removeprefix('nameddest='))
    d0=dest(j,kk); dd=rawarr(D[j][kk])
    rewrite.append({'from':src_k,'to':starts[j]+owner[j][dd[0].objgen],
                    'name':str(d0),'remote_file_removed':nm})
    return ('/A',d0)
  raise ValueError(('Nonlocal candidate action not permitted',mode,str(a)))
 def apply(w,kind,to):
  if kind:
   w['/A']=P.Dictionary(S=P.Name('/GoTo'),D=to)
   if '/Dest' in w:del w['/Dest']
  else:
   assert '/A' not in w
   w['/Dest']=to
 for i,doc in enumerate(PDFs):
  for j,old in enumerate(doc.pages):
   p=out.pages[starts[i]+j]
   oldan=old.obj.get('/Annots',[])
   newan=p.obj.get('/Annots',[])
   assert len(oldan)==len(newan)
   for u,v in zip(oldan,newan):
    if str(u.get('/Subtype'))!='/Link':raise ValueError('Only exact PDF link annotations were expected')
    ap,dd=trans(i,u,starts[i]+j)
    apply(v,ap,dd)
    assert list(u['/Rect'])==list(v['/Rect'])
    ann_count+=1
 def siblings(o):
  p=o.get('/First'); seen=set()
  while p is not None:
   assert p.objgen not in seen
   seen.add(p.objgen);yield p
   p=p.get('/Next')
 nroot=out.make_indirect(P.Dictionary(Type=P.Name('/Outlines')))
 out.Root['/Outlines']=nroot
 def add_children(parent,rows):
  pair=[]; c=0
  for i,old in rows:
   now=out.make_indirect(P.Dictionary(Title=P.String(str(old['/Title'])),Parent=parent))
   for k in ('/F','/C'):
    if k in old:now[k]=P.Array(list(old[k])) if k=='/C' else old[k]
   how,to=trans(i,old,'outline')
   apply(now,how,to)
   short=add_children(now,((i,a) for a in siblings(old)))
   if short and int(old.get('/Count',0))<0:now['/Count']=-short
   if pair:
    pair[-1]['/Next']=now;now['/Prev']=pair[-1]
   pair.append(now)
   c+=1+short
  if pair:
   parent['/First']=pair[0];parent['/Last']=pair[-1];parent['/Count']=c
  return c
 markcount=add_children(nroot,((i,m) for i,d in enumerate(PDFs) if '/Outlines' in d.Root for m in siblings(d.Root['/Outlines'])))
 nums=P.Array(); fz=[fitz.open(f) for f in files]
 expected=[]
 for i,x in enumerate(fz):
  expected.extend(logical_label(p) for p in x)
  # Read PDF-native labels, not the MuPDF display string for a Unicode /P.
  raw = PDFs[i].Root.get('/PageLabels')
  labels = sorted(P.NumberTree(raw).items()) if raw is not None else []
  if not labels or labels[0][0] != 0:
   labels.insert(0,(0,P.Dictionary(S=P.Name('/D'))))
  for pos,old in labels:
   place = starts[i] + pos
   if condense_body and front < place < len(out.pages)-1:
    continue
   v=P.Dictionary()
   if condense_body and place==front:
    v['/S']=P.Name('/D')
   else:
    for key in ('/P','/S','/St'):
     if key in old:
      if key=='/P':v[key]=P.String(bytes(old[key]))
      elif key=='/S':v[key]=P.Name(str(old[key]))
      else:v[key]=int(old[key])
   nums.append(place);nums.append(v)
 out.Root['/PageLabels']=P.Dictionary(Nums=nums)
 assert [str(k) for k in expected[front:-1]]==[str(i) for i in range(first,last+1)],expected
 if condense_body:
  last_label=nums[-1]
  assert int(nums[-2])==len(out.pages)-1 and bytes(last_label['/P']).hex()=='feff5c015e95' and '/S' not in last_label
 out.docinfo['/Title']=title
 out.docinfo['/Creator']='XeLaTeX / Chapter packets; reconstructed native LaTeX'
 out.Root['/Lang']=P.String('zh-CN')
 target=work/'batch.pdf';out.save(target,compress_streams=True)
 def flatoutline(f):
  return [(a,b,c,{'pos':x.get('to'),'zoom':x.get('zoom',0)}) for a,b,c,x in f.get_toc(simple=False)]
 def norm(a):
  if a is None:return None
  return (round(a.x,3),round(a.y,3))
 def met(d):
  return [(a,b,n,norm(v['pos']),round(v['zoom'],4)) for a,b,n,v in flatoutline(d)]
 proof=fitz.open(target)
 assert len(proof)==len(expected) and not proof.is_repaired
 assert [logical_label(p) for p in proof]==expected
 crumbs=met(proof); prior=[]
 for i,z in enumerate(fz):prior.extend((a,b,c+starts[i],u,v) for a,b,c,u,v in met(z))
 assert crumbs==prior and len(crumbs)==markcount,(len(crumbs),len(prior))
 validnames=proof.resolve_names()
 checked=0; changes=[]; low=0
 for i,d in enumerate(fz):
  for j,s in enumerate(d):
   p=proof[starts[i]+j]; got=p.get_links(); ori=s.get_links()
   assert p.rect==s.rect and len(got)==len(ori)
   assert not p.get_images(full=True) and p.get_text()==s.get_text()
   if p.get_pixmap(dpi=108).samples!=s.get_pixmap(dpi=108).samples:changes.append(starts[i]+j+1)
   for local,original in zip(got,ori):
    assert tuple(local['from'])==tuple(original['from'])
    assert local['kind'] in (fitz.LINK_GOTO,fitz.LINK_NAMED) and 0<=local['page']<len(proof),(i,j,local)
    if local['kind']==fitz.LINK_NAMED:assert local['nameddest'].startswith('packet-') and local['nameddest'] in validnames
    if original.get('kind') in (fitz.LINK_GOTO,fitz.LINK_NAMED) and original.get('page',-1)>=0:
     assert local['page']==starts[i]+original['page'] and norm(local.get('to'))==norm(original.get('to'))
     assert local.get('zoom',0)==original.get('zoom',0)
    checked+=1
 assert ann_count==checked and not changes,(ann_count,checked,changes)
 counts={'pages':len(proof),'links':checked,'bookmarks':markcount,'render_equal_108dpi':True,'reconstructed_names':len(nd),
         'anchors_per_packet':[len(b) for b in D],'chunks':sizes,'links_converted_to_same_document':rewrite,'SHA256':HASH(target)}
 prove=work/'packet-merge-audit.json'
 prove.write_text(json.dumps(counts,ensure_ascii=False,indent=2),'utf8')
 proof.close()
 for d in fz + PDFs: d.close()
 out.close()
 return counts
