package com.visionengine.studio;
import android.graphics.*;
final class Scene {
 static void draw(Canvas c,float t,String action,String text,Bitmap image){Paint p=new Paint(3);c.drawColor(0xff171d30);p.setColor(0xff303950);c.drawRect(0,380,360,640,p);p.setColor(0xff090d19);c.drawRect(110,100,250,380,p);float x=180+(action.equals("Caminhar")?35*(float)Math.sin(t*3):0);
 if(image!=null){float scale=Math.min(240f/image.getWidth(),340f/image.getHeight());float w=image.getWidth()*scale,h=image.getHeight()*scale;c.drawBitmap(image,null,new RectF(x-w/2,480-h,x+w/2,480),p);}else{p.setColor(0xff7187ac);p.setStrokeWidth(19);p.setStrokeCap(Paint.Cap.ROUND);c.drawLine(x-22,400,x-30,475,p);c.drawLine(x+22,400,x+30,475,p);c.drawLine(x-35,335,x-65,385,p);c.drawLine(x+35,335,x+75,action.equals("Acenar")?300+35*(float)Math.sin(t*6):385,p);p.setColor(0xff4e5d91);c.drawRoundRect(x-43,310,x+43,410,16,16,p);p.setColor(0xffd3a88e);c.drawOval(x-45,230,x+45,320,p);p.setColor(-1);c.drawCircle(x-17,267,9,p);c.drawCircle(x+17,267,9,p);p.setColor(0xff101019);c.drawCircle(x-17,267,4,p);c.drawCircle(x+17,267,4,p);c.drawOval(x-12,290,x+12,294+8*Math.abs((float)Math.sin(t*17)),p);}
 p.setColor(0xff101019);c.drawRect(0,520,360,640,p);p.setColor(0xfff1dc9c);p.setTextSize(19);p.setTextAlign(Paint.Align.CENTER);String line="";int y=548;for(String word:text.split("\\s+")){if(p.measureText(line+" "+word)>330){c.drawText(line,180,y,p);y+=24;line=word;}else line=(line+" "+word).trim();if(y>620)break;}if(y<=620)c.drawText(line,180,y,p);
 }
}
