"""Rough picture of one PDF page, drawn from its own operators: rectangles in their real colours,
text as red labels where it sits. Not a renderer (no fonts, no curves): enough to check a layout
on the VM, which has no poppler.   tools/pdf_page_sketch.py report.pdf <page from 0> out.png"""
import sys,re
from pypdf import PdfReader
from pypdf.generic import ContentStream
from PIL import Image, ImageDraw, ImageFont
pdf,pageno,out=sys.argv[1],int(sys.argv[2]),sys.argv[3]
r=PdfReader(pdf); p=r.pages[pageno]; W,H=float(p.mediabox[2]),float(p.mediabox[3]); S=2.5
im=Image.new('RGB',(int(W*S),int(H*S)),'white'); d=ImageDraw.Draw(im)
def mul(a,b): return (a[0]*b[0]+a[1]*b[2],a[0]*b[1]+a[1]*b[3],a[2]*b[0]+a[3]*b[2],a[2]*b[1]+a[3]*b[3],a[4]*b[0]+a[5]*b[2]+b[4],a[4]*b[1]+a[5]*b[3]+b[5])
def ap(m,x,y): return (m[0]*x+m[2]*y+m[4], m[1]*x+m[3]*y+m[5])
ctm=(1,0,0,1,0,0); stack=[]; fill=(0,0,0); stroke=(0,0,0); lw=1; rects=[]; path=[]
def px(x,y): return (x*S,(H-y)*S)
for ops,op in ContentStream(p.get_contents(),r).operations:
    op=op.decode() if isinstance(op,bytes) else op
    v=[float(x) for x in ops] if all(isinstance(x,(int,float)) or hasattr(x,'as_numeric') for x in ops) else ops
    if op=='q': stack.append((ctm,fill,stroke,lw))
    elif op=='Q' and stack: ctm,fill,stroke,lw=stack.pop()
    elif op=='cm': ctm=mul(tuple(v),ctm)
    elif op=='rg': fill=tuple(int(x*255) for x in v)
    elif op=='RG': stroke=tuple(int(x*255) for x in v)
    elif op=='g': fill=(int(v[0]*255),)*3
    elif op=='G': stroke=(int(v[0]*255),)*3
    elif op=='w': lw=v[0]
    elif op=='re': path.append(('re',v))
    elif op in('m','l'): path.append((op,v))
    elif op in('f','f*','B','S','b','s','n'):
        for kind,a in path:
            if kind=='re':
                x0,y0=ap(ctm,a[0],a[1]); x1,y1=ap(ctm,a[0]+a[2],a[1]+a[3])
                A=px(min(x0,x1),max(y0,y1)); Bp=px(max(x0,x1),min(y0,y1))
                d.rectangle([A,Bp], fill=fill if op in('f','f*','B','b') else None, outline=stroke if op in('B','S','b','s') else None, width=max(1,int(lw*abs(ctm[0])*S)))
        pts=[px(*ap(ctm,*a[:2])) for kind,a in path if kind in('m','l')]
        if len(pts)>=2 and op in('S','s','B','b'): d.line(pts+([pts[0]] if op in('s','b') else []),fill=stroke,width=max(1,int(lw*abs(ctm[0])*S)))
        elif len(pts)>=3 and op in('f','f*'): d.polygon(pts,fill=fill)
        path=[]
try: font=ImageFont.truetype('/usr/share/fonts/truetype/dejavu/DejaVuSans.ttf',int(7*S))
except Exception: font=ImageFont.load_default()
def vis(t,cm,tm,fd,fs):
    t=t.strip()
    if not t: return
    m=mul(tuple(tm),tuple(cm)); x,y=m[4],m[5]
    d.text(px(x,y+ (fs or 7)*abs(m[3])*0.8),t,fill=(200,0,0),font=font)
p.extract_text(visitor_text=vis)
im.save(out); print(im.size)
