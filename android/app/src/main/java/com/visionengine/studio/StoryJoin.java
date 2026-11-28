package com.visionengine.studio;
import android.content.Context;import android.media.*;import java.io.*;import java.nio.*;import java.util.*;
final class StoryJoin {
 static File join(Context ctx,List<File> files)throws Exception{
 File out=File.createTempFile("story",".mp4",ctx.getCacheDir());MediaMuxer mux=null;boolean started=false,success=false;
 try{mux=new MediaMuxer(out.getPath(),MediaMuxer.OutputFormat.MUXER_OUTPUT_MPEG_4);int video=-1,audio=-1;MediaFormat vf=null,af=null;
 for(File f:files){MediaExtractor e=new MediaExtractor();try{e.setDataSource(f.getPath());for(int i=0;i<e.getTrackCount();i++){MediaFormat fmt=e.getTrackFormat(i);String mime=fmt.getString(MediaFormat.KEY_MIME);if(mime.startsWith("video/")&&video<0){vf=fmt;video=mux.addTrack(fmt);}if(mime.startsWith("audio/")&&audio<0){af=fmt;audio=mux.addTrack(fmt);}}}finally{e.release();}}
 if(video<0)throw new IOException("Sem vídeo");mux.start();started=true;long offset=0;
 for(File f:files){MediaExtractor e=new MediaExtractor();long duration=0;try{e.setDataSource(f.getPath());for(int i=0;i<e.getTrackCount();i++){MediaFormat fmt=e.getTrackFormat(i);String mime=fmt.getString(MediaFormat.KEY_MIME);boolean isVideo=mime.startsWith("video/");int track=isVideo?video:audio;if(track<0)continue;if(!isVideo&&(!mime.equals(af.getString(MediaFormat.KEY_MIME))||fmt.getInteger(MediaFormat.KEY_SAMPLE_RATE)!=af.getInteger(MediaFormat.KEY_SAMPLE_RATE)||fmt.getInteger(MediaFormat.KEY_CHANNEL_COUNT)!=af.getInteger(MediaFormat.KEY_CHANNEL_COUNT)))throw new IOException("Use vozes com mesma taxa de amostragem e canais em todas as cenas");if(isVideo&&fmt.containsKey(MediaFormat.KEY_DURATION))duration=fmt.getLong(MediaFormat.KEY_DURATION);e.selectTrack(i);e.seekTo(0,MediaExtractor.SEEK_TO_CLOSEST_SYNC);ByteBuffer b=ByteBuffer.allocate(2*1024*1024);MediaCodec.BufferInfo info=new MediaCodec.BufferInfo();while(e.getSampleTime()>=0){b.clear();int n=e.readSampleData(b,0);if(n<0)break;info.set(0,n,offset+e.getSampleTime(),e.getSampleFlags());mux.writeSampleData(track,b,info);e.advance();}e.unselectTrack(i);}}finally{e.release();}if(duration<=0)throw new IOException("Duração inválida");offset+=duration;}
 mux.stop();started=false;success=true;return out;
 }finally{if(mux!=null){if(started)try{mux.stop();}catch(Exception ignored){}mux.release();}if(!success)out.delete();}
 }
}
