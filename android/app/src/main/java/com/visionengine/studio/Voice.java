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
 decodeAudio(src,out);return out;
 }catch(Exception e){out.delete();throw e;}finally{src.delete();}
 }
 static void decodeAudio(File src,File out)throws Exception{
 MediaExtractor ex=new MediaExtractor();MediaCodec dec=null;try{ex.setDataSource(src.getPath());MediaFormat fmt=null;for(int i=0;i<ex.getTrackCount();i++){MediaFormat f=ex.getTrackFormat(i);if(f.getString(MediaFormat.KEY_MIME).startsWith("audio/")){fmt=f;ex.selectTrack(i);break;}}if(fmt==null)throw new IOException("Arquivo sem áudio");
 dec=MediaCodec.createDecoderByType(fmt.getString(MediaFormat.KEY_MIME));fmt.setInteger(MediaFormat.KEY_PCM_ENCODING,AudioFormat.ENCODING_PCM_16BIT);dec.configure(fmt,null,null,0);dec.start();
 ByteArrayOutputStream pcm=new ByteArrayOutputStream();boolean inputEnd=false,outputEnd=false;int rate=fmt.getInteger(MediaFormat.KEY_SAMPLE_RATE),ch=fmt.getInteger(MediaFormat.KEY_CHANNEL_COUNT);MediaCodec.BufferInfo info=new MediaCodec.BufferInfo();long deadline=android.os.SystemClock.elapsedRealtime()+120000;
 while(!outputEnd){if(android.os.SystemClock.elapsedRealtime()>deadline)throw new IOException("Tempo limite de decodificação");if(!inputEnd){int i=dec.dequeueInputBuffer(10000);if(i>=0){ByteBuffer b=dec.getInputBuffer(i);b.clear();int n=ex.readSampleData(b,0);if(n<0){dec.queueInputBuffer(i,0,0,0,4);inputEnd=true;}else{dec.queueInputBuffer(i,0,n,ex.getSampleTime(),0);ex.advance();}}}
 int i=dec.dequeueOutputBuffer(info,10000);if(i==MediaCodec.INFO_OUTPUT_FORMAT_CHANGED){MediaFormat f=dec.getOutputFormat();rate=f.getInteger(MediaFormat.KEY_SAMPLE_RATE);ch=f.getInteger(MediaFormat.KEY_CHANNEL_COUNT);if(f.containsKey(MediaFormat.KEY_PCM_ENCODING)&&f.getInteger(MediaFormat.KEY_PCM_ENCODING)!=AudioFormat.ENCODING_PCM_16BIT)throw new IOException("PCM incompatível");}else if(i>=0){if(info.size>0){ByteBuffer b=dec.getOutputBuffer(i);b.position(info.offset);b.limit(info.offset+info.size);byte[] chunk=new byte[info.size];b.get(chunk);pcm.write(chunk);if(pcm.size()>64*1024*1024)throw new IOException("Áudio decodificado muito grande");}outputEnd=(info.flags&4)!=0;dec.releaseOutputBuffer(i,false);}}
 if(rate<=0||ch<1||ch>2)throw new IOException("Formato de áudio incompatível");byte[] raw=pcm.toByteArray();int frames=raw.length/(ch*2);if(frames==0)throw new IOException("Áudio vazio");int target=44100,count=(int)Math.round(frames*(double)target/rate);byte[] normalized=new byte[count*2];ByteBuffer input=ByteBuffer.wrap(raw).order(ByteOrder.LITTLE_ENDIAN),output=ByteBuffer.wrap(normalized).order(ByteOrder.LITTLE_ENDIAN);for(int i=0;i<count;i++){double pos=i*(double)rate/target;int lo=Math.min(frames-1,(int)pos),hi=Math.min(frames-1,lo+1);double frac=pos-lo;int sum=0;for(int c=0;c<ch;c++){int x=input.getShort((lo*ch+c)*2),y=input.getShort((hi*ch+c)*2);sum+=(int)Math.round(x+(y-x)*frac);}output.putShort((short)(sum/ch));}
 encodePcm(normalized,0,normalized.length,target,1,out);
 }finally{if(dec!=null)dec.release();ex.release();}
 }
 static void encode(File wav,File aac)throws Exception{
 byte[] bytes;try(FileInputStream in=new FileInputStream(wav);ByteArrayOutputStream out=new ByteArrayOutputStream()){byte[] b=new byte[8192];int n;while((n=in.read(b))!=-1)out.write(b,0,n);bytes=out.toByteArray();}
 ByteBuffer b=ByteBuffer.wrap(bytes).order(ByteOrder.LITTLE_ENDIAN);int rate=0,ch=0,bits=0,offset=0,len=0;for(int i=12;i+8<=bytes.length;){String tag=new String(bytes,i,4,java.nio.charset.StandardCharsets.US_ASCII);int size=b.getInt(i+4);if(size<0||size>bytes.length-i-8)throw new IOException("WAV inválido");if(tag.equals("fmt ")&&size>=16){if(b.getShort(i+8)!=1)throw new IOException("Formato de voz incompatível");ch=b.getShort(i+10);rate=b.getInt(i+12);bits=b.getShort(i+22);}if(tag.equals("data")){offset=i+8;len=size;break;}i+=8+size+(size&1);}
 if(rate<=0||ch<1||ch>2||bits!=16||len<=0)throw new IOException("PCM de voz incompatível");
 encodePcm(bytes,offset,len,rate,ch,aac);
 }
 static void encodePcm(byte[] bytes,int offset,int len,int rate,int ch,File aac)throws Exception{
 MediaCodec codec=MediaCodec.createEncoderByType("audio/mp4a-latm");MediaMuxer mux=null;boolean started=false;try{MediaFormat f=MediaFormat.createAudioFormat("audio/mp4a-latm",rate,ch);f.setInteger(MediaFormat.KEY_AAC_PROFILE,MediaCodecInfo.CodecProfileLevel.AACObjectLC);f.setInteger(MediaFormat.KEY_BIT_RATE,96000);codec.configure(f,null,null,MediaCodec.CONFIGURE_FLAG_ENCODE);codec.start();mux=new MediaMuxer(aac.getPath(),MediaMuxer.OutputFormat.MUXER_OUTPUT_MPEG_4);int pos=0,track=-1;boolean eos=false,end=false;MediaCodec.BufferInfo info=new MediaCodec.BufferInfo();long deadline=android.os.SystemClock.elapsedRealtime()+60000;
 while(!end){if(android.os.SystemClock.elapsedRealtime()>deadline)throw new IOException("Tempo limite AAC");if(!eos){int i=codec.dequeueInputBuffer(10000);if(i>=0){ByteBuffer in=codec.getInputBuffer(i);in.clear();int n=Math.min(in.remaining(),len-pos);n-=n%(ch*2);long pts=pos*1000000L/(rate*ch*2);if(n==0){codec.queueInputBuffer(i,0,0,pts,4);eos=true;}else{in.put(bytes,offset+pos,n);codec.queueInputBuffer(i,0,n,pts,0);pos+=n;}}}int o=codec.dequeueOutputBuffer(info,10000);if(o==MediaCodec.INFO_OUTPUT_FORMAT_CHANGED){track=mux.addTrack(codec.getOutputFormat());mux.start();started=true;}else if(o>=0){if(info.size>0&&(info.flags&2)==0){ByteBuffer out=codec.getOutputBuffer(o);out.position(info.offset);out.limit(info.offset+info.size);mux.writeSampleData(track,out,info);}end=(info.flags&4)!=0;codec.releaseOutputBuffer(o,false);}}
 }finally{codec.release();if(mux!=null){if(started)mux.stop();mux.release();}}
 }
 static void merge(File video,File audio,File output,long limit)throws Exception{MediaExtractor v=new MediaExtractor(),a=new MediaExtractor();MediaMuxer m=null;boolean started=false;try{v.setDataSource(video.getPath());a.setDataSource(audio.getPath());v.selectTrack(0);a.selectTrack(0);m=new MediaMuxer(output.getPath(),MediaMuxer.OutputFormat.MUXER_OUTPUT_MPEG_4);int vt=m.addTrack(v.getTrackFormat(0)),at=m.addTrack(a.getTrackFormat(0));m.start();started=true;copy(v,m,vt,Long.MAX_VALUE);copy(a,m,at,limit);}finally{v.release();a.release();if(m!=null){if(started)m.stop();m.release();}}}
 static void copy(MediaExtractor e,MediaMuxer m,int track,long limit){ByteBuffer b=ByteBuffer.allocate(2*1024*1024);MediaCodec.BufferInfo info=new MediaCodec.BufferInfo();while(e.getSampleTime()>=0&&e.getSampleTime()<limit){b.clear();int n=e.readSampleData(b,0);if(n<0)break;info.set(0,n,e.getSampleTime(),e.getSampleFlags());m.writeSampleData(track,b,info);e.advance();}}
}
