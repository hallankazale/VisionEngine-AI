package com.visionengine.studio;
import android.content.Context;
import android.net.Uri;
import android.util.AtomicFile;
import java.io.*;
import java.util.*;
import java.util.zip.*;
import org.json.*;
import java.nio.charset.StandardCharsets;

final class ProjectBackup {
 private static final long LIMIT=256L*1024*1024;
 private static final String[] FIELDS={"image","background","audio"};
 private static long copy(InputStream in,OutputStream out,long remaining)throws IOException{
  byte[] buffer=new byte[65536];long total=0;int n;
  while((n=in.read(buffer))!=-1){total+=n;if(total>remaining)throw new IOException("Backup excede limite");out.write(buffer,0,n);}return total;
 }
 static void save(Context c,Uri uri)throws Exception{
  File root=c.getFilesDir();JSONObject json=new JSONObject(new String(new AtomicFile(new File(root,"project.json")).readFully(),StandardCharsets.UTF_8));
  Map<String,File> media=new LinkedHashMap<>();JSONArray clips=json.getJSONArray("clips");
  for(int i=0;i<clips.length();i++){JSONObject clip=clips.getJSONObject(i);for(String field:FIELDS){
   String value=clip.optString(field);if(value.isEmpty())continue;
   File f=new File(field.equals("audio")?Uri.parse(value).getPath():value).getCanonicalFile();
   if(!f.isFile()||!f.getParentFile().equals(new File(root,"project_media").getCanonicalFile()))throw new IOException("Mídia indisponível");
   String name="media/"+f.getName();media.put(name,f);clip.put(field,name);
  }}
  byte[] manifest=json.toString().getBytes(StandardCharsets.UTF_8);long remaining=LIMIT-manifest.length;
  try(OutputStream raw=c.getContentResolver().openOutputStream(uri,"wt");ZipOutputStream zip=new ZipOutputStream(raw)){
   zip.putNextEntry(new ZipEntry("project.json"));zip.write(manifest);zip.closeEntry();
   for(Map.Entry<String,File> item:media.entrySet()){zip.putNextEntry(new ZipEntry(item.getKey()));try(InputStream in=new FileInputStream(item.getValue())){remaining-=copy(in,zip,remaining);}zip.closeEntry();}
  }
 }
 static void restore(Context c,Uri uri)throws Exception{
  File root=c.getFilesDir(),dir=new File(root,"project_media");if(!dir.exists()&&!dir.mkdirs())throw new IOException("Pasta indisponível");
  Map<String,File> media=new HashMap<>();List<File> created=new ArrayList<>();byte[] manifest=null;long remaining=LIMIT;boolean committed=false;
  try{
   try(InputStream raw=c.getContentResolver().openInputStream(uri);ZipInputStream zip=new ZipInputStream(raw)){
    ZipEntry entry;int count=0;
    while((entry=zip.getNextEntry())!=null){
     if(++count>1000)throw new IOException("Backup muito grande");
     String name=entry.getName();
     if(name.equals("project.json")&&manifest==null){ByteArrayOutputStream out=new ByteArrayOutputStream();remaining-=copy(zip,out,Math.min(remaining,1024*1024));manifest=out.toByteArray();}
     else if(name.matches("media/[A-Za-z0-9_.-]+")&&!media.containsKey(name)&&!entry.isDirectory()){
      File f=File.createTempFile("restored_",name.endsWith(".png")?".png":".audio",dir);created.add(f);
      try(OutputStream out=new FileOutputStream(f)){remaining-=copy(zip,out,remaining);}media.put(name,f);
     }else throw new IOException("Entrada inválida no backup");
     zip.closeEntry();
    }
   }
   if(manifest==null)throw new IOException("Projeto ausente");
   JSONObject json=new JSONObject(new String(manifest,StandardCharsets.UTF_8));json.getString("name");JSONArray clips=json.getJSONArray("clips");
   if(clips.length()>100)throw new IOException("Muitas cenas");
   for(int i=0;i<clips.length();i++){JSONObject clip=clips.getJSONObject(i);clip.getString("text");String action=clip.getString("action");int model=clip.getInt("model"),env=clip.getInt("env");long ms=clip.getLong("millis");
    if(model<0||model>7||env<0||env>3||ms<=0||ms>600000||!Arrays.asList("Acenar","Caminhar","Parado","Camadas animadas").contains(action))throw new IOException("Cena inválida");
    for(String field:FIELDS){String name=clip.optString(field);if(name.isEmpty())continue;File f=media.get(name);if(f==null||f.length()==0)throw new IOException("Mídia ausente");clip.put(field,field.equals("audio")?Uri.fromFile(f).toString():f.getAbsolutePath());}
   }
   AtomicFile target=new AtomicFile(new File(root,"project.json"));FileOutputStream out=target.startWrite();
   try{out.write(json.toString().getBytes(StandardCharsets.UTF_8));target.finishWrite(out);committed=true;}catch(Exception e){target.failWrite(out);throw e;}
  }finally{if(!committed)for(File f:created)f.delete();}
 }
}
