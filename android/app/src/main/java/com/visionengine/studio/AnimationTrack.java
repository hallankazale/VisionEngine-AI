package com.visionengine.studio;

import java.util.ArrayList;
import java.util.List;

/** Immutable transform track; shared by preview and offline rendering. */
final class AnimationTrack {
 static final class Pose {
  final float x,y,scale,rotation,alpha;
  Pose(float x,float y,float scale,float rotation,float alpha){
   if(!Float.isFinite(x)||!Float.isFinite(y)||!Float.isFinite(scale)||!Float.isFinite(rotation)||!Float.isFinite(alpha)||scale<=0||alpha<0||alpha>1)throw new IllegalArgumentException("Invalid transform");
   this.x=x;this.y=y;this.scale=scale;this.rotation=rotation;this.alpha=alpha;
  }
 }
 static final class Key {
  final long millis;final Pose pose;
  Key(long millis,Pose pose){if(millis<0||pose==null)throw new IllegalArgumentException("Invalid keyframe");this.millis=millis;this.pose=pose;}
 }
 private final List<Key> keys;
 AnimationTrack(List<Key> source){
  if(source==null||source.isEmpty()||source.size()>1000)throw new IllegalArgumentException("Invalid track");
  keys=new ArrayList<>(source);keys.sort((a,b)->Long.compare(a.millis,b.millis));
  for(int i=1;i<keys.size();i++)if(keys.get(i-1).millis==keys.get(i).millis)throw new IllegalArgumentException("Duplicate time");
 }
 Pose sample(long millis){
  if(millis<=keys.get(0).millis)return keys.get(0).pose;
  int last=keys.size()-1;if(millis>=keys.get(last).millis)return keys.get(last).pose;
  int lo=0,hi=last;while(hi-lo>1){int mid=(hi+lo)/2;if(keys.get(mid).millis<=millis)lo=mid;else hi=mid;}
  Key a=keys.get(lo),b=keys.get(hi);float f=(float)((double)(millis-a.millis)/(b.millis-a.millis));
  Pose p=a.pose,q=b.pose;return new Pose(mix(p.x,q.x,f),mix(p.y,q.y,f),mix(p.scale,q.scale,f),mix(p.rotation,q.rotation,f),mix(p.alpha,q.alpha,f));
 }
 private static float mix(float a,float b,float f){return (float)((1.0-f)*a+f*(double)b);}
}
