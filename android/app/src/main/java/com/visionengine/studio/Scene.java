package com.visionengine.studio;
import android.graphics.*;
final class Scene {
 static final Paint p=new Paint(3);
 static void fill(Canvas c,int color,float... xy){Path path=new Path();path.moveTo(xy[0],xy[1]);for(int i=2;i<xy.length;i+=2)path.lineTo(xy[i],xy[i+1]);path.close();p.setColor(color);c.drawPath(path,p);}
 static void oval(Canvas c,int color,float x,float y,float w,float h){p.setColor(color);c.drawOval(x,y,x+w,y+h,p);}
 static void limb(Canvas c,float x,float y,float ex,float ey,float width,int color){p.setStrokeCap(Paint.Cap.ROUND);p.setStrokeWidth(width+4);p.setColor(0xff151823);c.drawLine(x,y,ex,ey,p);p.setStrokeWidth(width);p.setColor(color);c.drawLine(x,y,ex,ey,p);}
 static synchronized void draw(Canvas c,float t,String action,String text,Bitmap image,int model,int setting,Bitmap background){
 if(background==null){p.setShader(new LinearGradient(0,0,360,640,new int[]{0xff34445b,0xff70452c,0xff32594a,0xff4c376c}[setting],0xff080c16,Shader.TileMode.CLAMP));c.drawRect(0,0,360,640,p);p.setShader(null);
 fill(c,0xff202a39,0,0,92,120,92,400,0,520);fill(c,0xff151e2c,360,0,268,120,268,400,360,520);
 fill(c,0xff293343,0,520,92,400,268,400,360,520,360,640,0,640);
 p.setColor(0xff0b111b);c.drawRect(112,130,248,400,p);p.setColor(0xff48536a);p.setStrokeWidth(4);p.setStyle(Paint.Style.STROKE);c.drawRect(112,130,248,400,p);p.setStyle(Paint.Style.FILL);
 oval(c,0xffd5aa63,228,270,7,7);oval(c,0x66000000,75,467,210,35);}else{float scale=Math.max(360f/background.getWidth(),640f/background.getHeight())*(1.06f+0.025f*(float)Math.sin(t*.5));float w=background.getWidth()*scale,h=background.getHeight()*scale;p.setColor(-1);c.drawBitmap(background,null,new RectF((360-w)/2,(640-h)/2,(360+w)/2,(640+h)/2),p);}
 if(action.equals("Camadas animadas")){
  // Two independent tracks share the same clock in preview and export.
  float phase=(t%4f)*1000f;
  AnimationTrack track=new AnimationTrack(java.util.Arrays.asList(
   new AnimationTrack.Key(0,new AnimationTrack.Pose(65,360,.65f,-8,1)),
   new AnimationTrack.Key(2000,new AnimationTrack.Pose(295,290,.9f,8,.85f)),
   new AnimationTrack.Key(4000,new AnimationTrack.Pose(65,360,.65f,-8,1))));
  if(image!=null){
   float ratio=Math.min(150f/image.getWidth(),230f/image.getHeight());
   new SpriteLayer(image,track,image.getWidth()*ratio,image.getHeight()*ratio,.7f).draw(c,(long)phase,0,0);
  }else{
   c.save();AnimationTrack.Pose pose=track.sample((long)phase);c.translate(pose.x,pose.y);c.rotate(pose.rotation);
   oval(c,0xffb7c5e8,-18,-42,36,36);limb(c,0,-4,0,43,28,0xff536e99);limb(c,0,35,-18,70,12,0xff536e99);limb(c,0,35,18,70,12,0xff536e99);c.restore();
  }
  AnimationTrack other=new AnimationTrack(java.util.Arrays.asList(
   new AnimationTrack.Key(0,new AnimationTrack.Pose(300,180,1,0,.3f)),
   new AnimationTrack.Key(2000,new AnimationTrack.Pose(60,230,1,180,1)),
   new AnimationTrack.Key(4000,new AnimationTrack.Pose(300,180,1,360,.3f))));
  AnimationTrack.Pose q=other.sample((long)phase);c.save();c.translate(q.x,q.y);c.rotate(q.rotation);
  fill(c,((int)(q.alpha*255)<<24)|0x00f1dc9c,0,-15,10,0,0,15,-10,0);c.restore();
 }
 float x=180+(action.equals("Caminhar")?35*(float)Math.sin(t*3):0), step=action.equals("Caminhar")?18*(float)Math.sin(t*7):0;
 if(action.equals("Camadas animadas")){}else if(image!=null){float scale=Math.min(240f/image.getWidth(),340f/image.getHeight());float w=image.getWidth()*scale,h=image.getHeight()*scale;p.setColor(-1);c.drawBitmap(image,null,new RectF(x-w/2,480-h+3*(float)Math.sin(t*3),x+w/2,480+3*(float)Math.sin(t*3)),p);}
 else{
 c.save();c.translate(x,0);int coat=new int[]{0xff526984,0xff795039,0xffa44d78,0xff282b38,0xff397c71,0xffab7a38,0xff6555a2,0xff8a4545}[model];
 limb(c,-20,390,-24+step,474,25,0xff35465b);limb(c,20,390,24-step,474,25,0xff28394d);
 oval(c,0xff10141d,-43+step,467,37,16);oval(c,0xff10141d,7-step,467,37,16);
 limb(c,-43,326,-63,381,23,coat);oval(c,0xffc99a7c,-75,372,23,27);
 float handY=action.equals("Acenar")?268+25*(float)Math.sin(t*6):381;
 limb(c,43,326,66,350,24,0xff405570);limb(c,66,350,83,handY,19,coat);oval(c,0xffc99a7c,72,handY-12,23,25);
 fill(c,0xff182332,-49,313,-24,297,24,297,49,313,40,410,-40,410);
 fill(c,coat,-45,315,-20,302,0,330,20,302,45,315,35,400,-35,400);
 fill(c,0xff354963,0,330,20,302,45,315,35,400,0,400);
 p.setColor(0xffc5ad72);c.drawRect(-31,345,-10,359,p);p.setColor(0xff192635);c.drawRect(12,345,32,366,p);
 p.setColor(0xff182332);c.drawRect(-40,396,40,409,p);p.setColor(0xffa6a9ae);c.drawRect(-8,396,8,409,p);
 oval(c,0xffa97961,-17,281,34,35);oval(c,0xffb7886d,-49,251,18,29);oval(c,0xffb7886d,31,251,18,29);
 p.setShader(new LinearGradient(-42,230,43,300,0xffebc5a1,0xffa97560,Shader.TileMode.CLAMP));c.drawRoundRect(-42,216,42,303,28,28,p);p.setShader(null);
 fill(c,0xff25232b,-43,249,-45,224,-32,207,-9,200,22,204,43,219,42,249,31,232,10,224,-15,230,-32,242);
 fill(c,0xff41363a,-38,224,-24,211,10,207,31,218,6,216,-18,224);
 if(model==1||model==5){oval(c,coat,-46,204,92,30);p.setColor(coat);c.drawRect(-48,228,53,237,p);}if(model==2||model==6){oval(c,0xff35252b,-48,220,15,83);oval(c,0xff35252b,33,220,15,83);}if(model==3||model==7){oval(c,0xff30282a,-33,276,66,28);}if(model==4){p.setColor(0xff202530);c.drawRect(-32,251,32,263,p);}boolean blink=(t%3.4f)>3.25f;
 for(int dx:new int[]{-18,18}){oval(c,0xff392d31,dx-13,246,26,5);oval(c,0xfff5e9db,dx-11,253,22,blink?2:13);if(!blink){oval(c,0xff53656a,dx-4,254,9,11);oval(c,0xff10141c,dx-2,256,5,7);oval(c,-1,dx-2,254,3,3);}}
 fill(c,0xffad7962,0,258,-6,278,5,279);oval(c,0xff633b39,-12,286,24,5+8*Math.abs((float)Math.sin(t*17)));
 c.restore();}
 if(text.trim().isEmpty())return;
 p.setColor(0xff101019);c.drawRect(0,520,360,640,p);p.setColor(0xfff1dc9c);p.setTextSize(19);p.setTextAlign(Paint.Align.CENTER);String line="";int y=548;for(String word:text.split("\\s+")){if(p.measureText(line+" "+word)>330){c.drawText(line,180,y,p);y+=24;line=word;}else line=(line+" "+word).trim();if(y>620)break;}if(y<=620)c.drawText(line,180,y,p);p.setTextAlign(Paint.Align.LEFT);
 }
}
