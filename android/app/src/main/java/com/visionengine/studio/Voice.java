package com.visionengine.studio;
import android.content.Context;import android.speech.tts.*;import android.media.*;import java.io.*;import java.nio.*;import java.util.*;import java.util.concurrent.*;
final class Voice {
 static File create(Context ctx,String text)throws Exception{
 File wav=File.createTempFile("speech",".wav",ctx.getCacheDir()),aac=File.createTempFile("speech",".m4a",ctx.getCacheDir());CountDownLatch init=new CountDownLatch(1),done=new CountDownLatch(1);int[] state={-1,-1};
 TextToSpeech tts=new TextToSpeech(ctx,s->{state[0]=s;init.countDown();});
 try{if(!init.await(30,TimeUnit.SECONDS)||state[0]!=TextToSpeech.SUCCESS)throw new IOException("Voz Android indisponível");
 if(tts.setLanguage(new Locale("pt","BR"))<0)throw new IOException("Instale a voz português Brasil nas configurações Android");
 tts.setOnUtteranceProgressListener(new UtteranceProgressListener(){public void onStart(String id){}public void onDone(String id){state[1]=0;done.countDown();}public void onError(String id){done.countDown();}});
 if(tts.synthesizeToFile(text,new android.os.Bundle(),wav,"voice")!=0||!done.await(60,TimeUnit.SECONDS)||state[1]!=0)throw new IOException("Falha ao gerar voz");
 encode(wav,aac);return aac;
 }catch(Exception e){aac.delete();throw e;}finally{tts.shutdown();wav.delete();}
 }
 static long duration(Context ctx,android.net.Uri uri)throws Exception{MediaMetadataRetriever m=new MediaMetadataRetriever();try{m.setDataSource(ctx,uri);long ms=Long.parseLong(m.extractMetadata(MediaMetadataRetriever.METADATA_KEY_DURATION));if(ms<=0||ms>300000)throw new IOException("Áudio deve ter até 5 minutos");return ms;}finally{m.release();}}
 static File importAudio(Context ctx,android.net.Uri uri)throws Exception{
 File src=File.createTempFile("import",".audio",ctx.getCacheDir()),out=File.createTempFile("import",".m4a",ctx.getCacheDir());
 try{try(InputStream in=ctx.getContentResolver().openInputStream(uri);OutputStream os=new FileOutputStream(src)){if(in==null)throw new IOException("Áudio indisponível");byte[] buf=new byte[8192];int n,total=0;while((n=in.read(buf))!=-1){total+=n;if(total>20*1024*1024)throw new IOException("Limite de 20 MB");os.write(buf,0,n);}}
 try(RandomAccessFile f=new RandomAccessFile(src,"r")){if(f.length()>12&&f.readInt()==0x52494646){encode(src,out);return out;}}
 MediaExtractor ex=new MediaExtractor();try{ex.setDataSource(src.getPath());for(int i=0;i<ex.getTrackCount();i++){if("audio/mp4a-latm".equals(ex.getTrackFormat(i).getString(MediaFormat.KEY_MIME))){ex.selectTrack(i);MediaMuxer mux=new MediaMuxer(out.getPath(),MediaMuxer.OutputFormat.MUXER_OUTPUT_MPEG_4);try{int track=mux.addTrack(ex.getTrackFormat(i));mux.start();copy(ex,mux,track,Long.MAX_VALUE);mux.stop();}finally{mux.release();}return out;}}}finally{ex.release();}throw new IOException("Use WAV PCM 16 bits ou M4A AAC; converta MP3 antes de importar");
 }catch(Exception e){out.delete();throw e;}finally{src.delete();}
 }
 static void encode(File wav,File aac)throws Exception{
 byte[] bytes;try(FileInputStream in=new FileInputStream(wav);ByteArrayOutputStream out=new ByteArrayOutputStream()){byte[] b=new byte[8192];int n;while((n=in.read(b))!=-1)out.write(b,0,n);bytes=out.toByteArray();}
 ByteBuffer b=ByteBuffer.wrap(bytes).order(ByteOrder.LITTLE_ENDIAN);int rate=0,ch=0,bits=0,offset=0,len=0;for(int i=12;i+8<=bytes.length;){String tag=new String(bytes,i,4,java.nio.charset.StandardCharsets.US_ASCII);int size=b.getInt(i+4);if(size<0||size>bytes.length-i-8)throw new IOException("WAV inválido");if(tag.equals("fmt ")&&size>=16){if(b.getShort(i+8)!=1)throw new IOException("Formato de voz incompatível");ch=b.getShort(i+10);rate=b.getInt(i+12);bits=b.getShort(i+22);}if(tag.equals("data")){offset=i+8;len=size;break;}i+=8+size+(size&1);}
 if(rate<=0||ch<1||ch>2||bits!=16||len<=0)throw new IOException("PCM de voz incompatível");
 MediaCodec codec=MediaCodec.createEncoderByType("audio/mp4a-latm");MediaMuxer mux=null;boolean started=false;try{MediaFormat f=MediaFormat.createAudioFormat("audio/mp4a-latm",rate,ch);f.setInteger(MediaFormat.KEY_AAC_PROFILE,MediaCodecInfo.CodecProfileLevel.AACObjectLC);f.setInteger(MediaFormat.KEY_BIT_RATE,96000);codec.configure(f,null,null,MediaCodec.CONFIGURE_FLAG_ENCODE);codec.start();mux=new MediaMuxer(aac.getPath(),MediaMuxer.OutputFormat.MUXER_OUTPUT_MPEG_4);int pos=0,track=-1;boolean eos=false,end=false;MediaCodec.BufferInfo info=new MediaCodec.BufferInfo();long deadline=android.os.SystemClock.elapsedRealtime()+60000;
 while(!end){if(android.os.SystemClock.elapsedRealtime()>deadline)throw new IOException("Tempo limite AAC");if(!eos){int i=codec.dequeueInputBuffer(10000);if(i>=0){ByteBuffer in=codec.getInputBuffer(i);in.clear();int n=Math.min(in.remaining(),len-pos);n-=n%(ch*2);long pts=pos*1000000L/(rate*ch*2);if(n==0){codec.queueInputBuffer(i,0,0,pts,4);eos=true;}else{in.put(bytes,offset+pos,n);codec.queueInputBuffer(i,0,n,pts,0);pos+=n;}}}int o=codec.dequeueOutputBuffer(info,10000);if(o==MediaCodec.INFO_OUTPUT_FORMAT_CHANGED){track=mux.addTrack(codec.getOutputFormat());mux.start();started=true;}else if(o>=0){if(info.size>0&&(info.flags&2)==0){ByteBuffer out=codec.getOutputBuffer(o);out.position(info.offset);out.limit(info.offset+info.size);mux.writeSampleData(track,out,info);}end=(info.flags&4)!=0;codec.releaseOutputBuffer(o,false);}}
 }finally{codec.release();if(mux!=null){if(started)mux.stop();mux.release();}}
 }
 static void merge(File video,File audio,File output,long limit)throws Exception{MediaExtractor v=new MediaExtractor(),a=new MediaExtractor();MediaMuxer m=null;boolean started=false;try{v.setDataSource(video.getPath());a.setDataSource(audio.getPath());v.selectTrack(0);a.selectTrack(0);m=new MediaMuxer(output.getPath(),MediaMuxer.OutputFormat.MUXER_OUTPUT_MPEG_4);int vt=m.addTrack(v.getTrackFormat(0)),at=m.addTrack(a.getTrackFormat(0));m.start();started=true;copy(v,m,vt,Long.MAX_VALUE);copy(a,m,at,limit);}finally{v.release();a.release();if(m!=null){if(started)m.stop();m.release();}}}
 static void copy(MediaExtractor e,MediaMuxer m,int track,long limit){ByteBuffer b=ByteBuffer.allocate(2*1024*1024);MediaCodec.BufferInfo info=new MediaCodec.BufferInfo();while(e.getSampleTime()>=0&&e.getSampleTime()<limit){b.clear();int n=e.readSampleData(b,0);if(n<0)break;info.set(0,n,e.getSampleTime(),e.getSampleFlags());m.writeSampleData(track,b,info);e.advance();}}
}
