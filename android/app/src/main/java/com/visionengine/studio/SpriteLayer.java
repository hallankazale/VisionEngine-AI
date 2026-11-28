package com.visionengine.studio;

import android.graphics.Bitmap;
import android.graphics.Canvas;
import android.graphics.Paint;
import android.graphics.RectF;

/** Draws one independent sprite in logical scene coordinates. */
final class SpriteLayer {
 private final Bitmap bitmap;
 private final AnimationTrack track;
 private final float width,height,depth;
 private final Paint paint=new Paint(Paint.ANTI_ALIAS_FLAG|Paint.FILTER_BITMAP_FLAG);
 private final RectF bounds;
 SpriteLayer(Bitmap bitmap,AnimationTrack track,float width,float height,float depth){
  if(bitmap==null||track==null||!Float.isFinite(width)||!Float.isFinite(height)||width<=0||height<=0||!Float.isFinite(depth)||depth<0||depth>1)throw new IllegalArgumentException("Invalid sprite");
  this.bitmap=bitmap;this.track=track;this.width=width;this.height=height;this.depth=depth;
  bounds=new RectF(-width/2,-height/2,width/2,height/2);
 }
 void draw(Canvas canvas,long millis,float cameraX,float cameraY){
  AnimationTrack.Pose pose=track.sample(millis);
  int saved=canvas.save();try{
   canvas.translate(pose.x-cameraX*depth,pose.y-cameraY*depth);
   canvas.rotate(pose.rotation);canvas.scale(pose.scale,pose.scale);
   paint.setAlpha(Math.round(pose.alpha*255));canvas.drawBitmap(bitmap,null,bounds,paint);
  }finally{canvas.restoreToCount(saved);}
 }
}
