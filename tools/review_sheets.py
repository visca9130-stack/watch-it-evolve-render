"""Contact sheets: 3 columns x 8 rows (768 px wide) per film, timestamped. Usage: review_sheets.py RAW OUT"""
import os,sys,json,subprocess
from PIL import Image,ImageDraw,ImageFont
raw,out=sys.argv[1:3]; N=int(sys.argv[3]) if len(sys.argv)>3 else 24; os.makedirs(out+'/sheets',exist_ok=True); info={}
font=ImageFont.truetype('/usr/share/fonts/truetype/dejavu/DejaVuSans-Bold.ttf',18)
for f in sorted(os.listdir(raw)):
    p=os.path.join(raw,f)
    j=json.loads(subprocess.run(['ffprobe','-v','error','-select_streams','v:0','-show_entries','stream=width,height','-show_entries','format=duration','-of','json',p],capture_output=True,text=True).stdout or '{}')
    d=float(j.get('format',{}).get('duration',0) or 0); s=(j.get('streams') or [{}])[0]
    info[f]={'dur':round(d,1),'w':s.get('width'),'h':s.get('height')}
    n=N; cols=3; fw,fh=256,170; sh=Image.new('RGB',(cols*fw,((n+cols-1)//cols)*fh),'black'); dr=ImageDraw.Draw(sh)
    a,b=(d*0.01,d*0.98) if n>3 else (0.2,max(0.3,d-0.3))
    for i in range(n):
        t=a+(b-a)*i/(n-1); o=os.path.join(out,'fr.jpg')
        subprocess.run(['ffmpeg','-v','error','-y','-ss',f'{t:.2f}','-i',p,'-frames:v','1','-vf',f'scale={fw}:{fh-4}:force_original_aspect_ratio=decrease',o],capture_output=True)
        x=(i%cols)*fw; y=(i//cols)*fh
        if os.path.exists(o): im=Image.open(o); sh.paste(im,(x+(fw-im.width)//2,y)); os.remove(o)
        dr.rectangle([x,y,x+72,y+21],fill='black'); dr.text((x+3,y+1),f'{int(t//60)}:{t%60:04.1f}',fill='yellow',font=font)
    sh.save(os.path.join(out,'sheets',os.path.splitext(f)[0]+'.jpg'),quality=85)
json.dump(info,open(os.path.join(out,'footage.json'),'w'),indent=1)
print('sheets',len(info))
