package com.visionengine.studio;
import android.content.Context;
import android.graphics.Bitmap;
import android.graphics.BitmapFactory;
import java.io.*;
import java.util.*;
final class LocalImageEngine {
 static File model(Context c){return new File(c.getFilesDir(),"diffusion.gguf");}
 static Bitmap generate(Context c,String prompt) throws Exception {
  File executable=new File(c.getApplicationInfo().nativeLibraryDir,"libsd.so");
  if(!executable.canExecute())throw new IOException("Motor ARM64 indisponível nesta compilação");
  if(!model(c).isFile())throw new IOException("Importe um modelo SD 1.5 GGUF primeiro");
  File output=File.createTempFile("diffusion",".png",c.getCacheDir());
  output.delete();
  Process process=null;
  try {
   process=new ProcessBuilder(executable.getAbsolutePath(),"-m",model(c).getAbsolutePath(),"-p",prompt,"-W","256","-H","384","--steps","20","-t","2","-o",output.getAbsolutePath()).redirectErrorStream(true).start();
   String last="";try(BufferedReader reader=new BufferedReader(new InputStreamReader(process.getInputStream()))){String line;while((line=reader.readLine())!=null){last=line;android.util.Log.d("VisionDiffusion",line);}}
   if(process.waitFor()!=0)throw new IOException("Falha no motor: "+last);
   Bitmap bitmap=BitmapFactory.decodeFile(output.getAbsolutePath());
   if(bitmap==null)throw new IOException("Motor não produziu imagem válida");
   return bitmap;
  }finally{if(process!=null)process.destroy();output.delete();}
 }
 static void install(Context c,android.net.Uri uri)throws IOException{
  File target=model(c),temp=new File(c.getFilesDir(),"diffusion.tmp");
  try(InputStream in=c.getContentResolver().openInputStream(uri);OutputStream out=new FileOutputStream(temp)){
   if(in==null)throw new IOException("Arquivo indisponível");
   byte[] header=new byte[4];new DataInputStream(in).readFully(header);
   if(!Arrays.equals(header,new byte[]{71,71,85,70}))throw new IOException("Modelo GGUF inválido");
   out.write(header);byte[] buffer=new byte[65536];int n;while((n=in.read(buffer))!=-1)out.write(buffer,0,n);
  }catch(IOException e){temp.delete();throw e;}
  if(!temp.renameTo(target)){temp.delete();throw new IOException("Falha ao instalar modelo");}
 }
}
