package com.visionengine.studio;
import android.app.*;import android.os.*;import android.content.*;import android.graphics.*;import android.graphics.drawable.GradientDrawable;import android.view.*;import android.widget.*;
public class StudioActivity extends Activity {
 int bg=0xff101019, surface=0xff20202e, accent=0xff9475ff; LinearLayout page; Preview preview; EditText script; Spinner action,character,setting,duration; android.net.Uri audioUri; TextView status; Bitmap image,background; long audioMillis;
 int dp(float n){return (int)(n*getResources().getDisplayMetrics().density);}
 GradientDrawable shape(int c,int r){GradientDrawable d=new GradientDrawable();d.setColor(c);d.setCornerRadius(dp(r));return d;}
 TextView label(String s,int size,int color){TextView t=new TextView(this);t.setText(s);t.setTextSize(size);t.setTextColor(color);return t;}
 void add(View v,int h){LinearLayout.LayoutParams p=new LinearLayout.LayoutParams(-1,h<0?h:dp(h));p.bottomMargin=dp(12);page.addView(v,p);}
 void button(String s,int color,Runnable run){TextView b=label(s,16,0xffffffff);b.setGravity(17);b.setBackground(shape(color,16));b.setOnClickListener(v->run.run());add(b,54);}
 public void onCreate(Bundle b){super.onCreate(b);home();}
 void layout(){getWindow().setStatusBarColor(bg);getWindow().setNavigationBarColor(bg);ScrollView scroll=new ScrollView(this);scroll.setFillViewport(true);page=new LinearLayout(this);page.setOrientation(1);page.setPadding(dp(20),dp(20),dp(20),dp(20));page.setBackgroundColor(bg);scroll.addView(page);setContentView(scroll);}
 void editor(){if(busy)return;layout();
 add(label("VISIONENGINE  /  STUDIO  0.5",13,accent),-2);TextView title=label("Crie sua próxima cena",26,0xffffffff);title.setTypeface(null,1);add(title,-2);add(label("PROJETO 01   •   VERTICAL 9:16",12,0xffaaaabd),-2);
 preview=new Preview();add(preview,320);
 add(label("ELENCO • 8 PERSONAGENS",12,accent),-2);
 character=picker(new String[]{"Vigilante","Caminhoneiro","Apresentadora","Misterioso","Investigador","Operário","Artista","Vilão"});
 setting=picker(new String[]{"Noite azul","Âmbar","Verde","Violeta"});
 duration=picker(new String[]{"5 segundos","10 segundos","15 segundos","30 segundos"});
 button("♫  Importar voz WAV / M4A",surface,()->{Intent i=new Intent(Intent.ACTION_OPEN_DOCUMENT);i.setType("audio/*");i.addCategory(Intent.CATEGORY_OPENABLE);startActivityForResult(i,8);});
 button("Remover áudio • cena silenciosa",surface,()->{audioUri=null;audioMillis=0;duration.setEnabled(true);status.setText("Duração manual");});
 button("＋ Importar imagem do cenário",surface,()->{Intent i=new Intent(Intent.ACTION_OPEN_DOCUMENT);i.setType("image/*");i.addCategory(Intent.CATEGORY_OPENABLE);startActivityForResult(i,9);});
 button("Usar cenário padrão",surface,()->{background=null;});
 button("Usar personagem da biblioteca",surface,()->{image=null;});
 button("＋  Importar personagem",surface,()->{Intent i=new Intent(Intent.ACTION_OPEN_DOCUMENT);i.setType("image/*");i.addCategory(Intent.CATEGORY_OPENABLE);startActivityForResult(i,7);});
 add(label("DIREÇÃO DE CENA",12,accent),-2);action=new Spinner(this);action.setAdapter(new ArrayAdapter<String>(this,android.R.layout.simple_spinner_dropdown_item,new String[]{"Acenar","Caminhar","Parado"}));action.setBackground(shape(surface,12));add(action,48);
 script=new EditText(this);script.setTextColor(-1);script.setHintTextColor(0xffaaaabd);script.setHint("Legenda opcional (não gera voz)");script.setText("");script.setPadding(dp(12),dp(8),dp(12),dp(8));script.setBackground(shape(surface,14));add(script,88);
 status=label("Importe a fala • duração automática",13,0xffaaaabd);add(status,-2);
 button("＋ Salvar cena no projeto",accent,()->saveScene());
 button("Voltar ao projeto",surface,()->home());
 }
 Spinner picker(String[] items){Spinner s=new Spinner(this);s.setAdapter(new ArrayAdapter<String>(this,android.R.layout.simple_spinner_dropdown_item,items));s.setBackground(shape(surface,12));add(s,48);return s;}
 protected void onActivityResult(int req,int result,Intent data){super.onActivityResult(req,result,data);if(req==8&&result==RESULT_OK&&data!=null){try{long ms=Voice.duration(this,data.getData());audioUri=data.getData();audioMillis=ms;duration.setEnabled(false);status.setText(String.format(java.util.Locale.US,"Áudio • %.3f segundos",ms/1000.0));}catch(Exception e){status.setText("Erro: "+e.getMessage());}return;}if((req==7||req==9)&&result==RESULT_OK&&data!=null){try{ImageDecoder.Source source=ImageDecoder.createSource(getContentResolver(),data.getData());Bitmap loaded=ImageDecoder.decodeBitmap(source,(decoder,info,s)->{int w=info.getSize().getWidth(),h=info.getSize().getHeight();float scale=Math.min(1f,720f/Math.max(w,h));decoder.setTargetSize(Math.max(1,(int)(w*scale)),Math.max(1,(int)(h*scale)));decoder.setAllocator(ImageDecoder.ALLOCATOR_SOFTWARE);});if(req==9)background=loaded;else image=loaded;}catch(Exception e){status.setText(e.getMessage());}}}
 class Preview extends View {Preview(){super(StudioActivity.this);} protected void onDraw(Canvas c){super.onDraw(c);c.save();c.scale(getWidth()/360f,getHeight()/640f);Scene.draw(c,(SystemClock.uptimeMillis()%5000)/1000f,action==null?"Acenar":action.getSelectedItem().toString(),script==null?"":script.getText().toString(),image,character==null?0:character.getSelectedItemPosition(),setting==null?0:setting.getSelectedItemPosition(),background);c.restore();postInvalidateDelayed(42);}}
 final java.util.ArrayList<Clip> clips=new java.util.ArrayList<>();
 String project="";
 static class Clip {String text,action;int model,env;long millis;Bitmap image,background;android.net.Uri audio;}
 void home(){layout();add(label("VISIONENGINE  /  STUDIO  0.5",13,accent),-2);add(label("Seu estúdio criativo",28,-1),-2);add(label("PROJETOS • ELENCO • CENAS • VOZES",12,0xffc6a56b),-2);
 button("＋ Novo projeto",accent,()->{if(busy)return;EditText name=new EditText(this);name.setHint("Nome da história");new AlertDialog.Builder(this).setTitle("Nova história").setView(name).setPositiveButton("Criar",(d,w)->{project=name.getText().toString().trim();if(project.isEmpty())project="Sem título";clips.clear();image=null;background=null;audioUri=null;audioMillis=0;home();}).setNegativeButton("Cancelar",null).show();});
 if(project.isEmpty()){add(label("Nenhum projeto aberto. Comece uma história do zero.",16,0xffaaaabd),-2);return;}
 add(label(project,24,-1),-2);button("＋ Criar cena • personagem, cenário e voz",surface,()->{image=null;background=null;audioUri=null;audioMillis=0;editor();});
 add(label("ROTEIRO / TIMELINE • "+clips.size()+" cenas",13,accent),-2);
 for(int i=0;i<clips.size();i++){final int index=i;Clip c=clips.get(i);button((i+1)+"  •  "+new String[]{"Vigilante","Caminhoneiro","Apresentadora","Misterioso","Investigador","Operário","Artista","Vilão"}[c.model]+"  /  "+String.format(java.util.Locale.US,"%.2fs",c.millis/1000.0),surface,()->new AlertDialog.Builder(this).setTitle("Cena "+(index+1)).setMessage(c.text).setPositiveButton("OK",null).setNegativeButton("Excluir",(d,w)->{clips.remove(index);home();}).show());}
 status=label("Pronto",14,0xffaaaabd);add(status,-2);button("▶ Exportar história",accent,()->exportStory());}
 void saveScene(){Clip c=new Clip();c.text=script.getText().toString();c.action=action.getSelectedItem().toString();c.model=character.getSelectedItemPosition();c.env=setting.getSelectedItemPosition();c.millis=audioUri!=null?audioMillis:1000L*new int[]{5,10,15,30}[duration.getSelectedItemPosition()];c.image=image;c.background=background;c.audio=audioUri;clips.add(c);home();}
 void exportStory(){if(busy||clips.isEmpty()){if(clips.isEmpty())status.setText("Adicione uma cena primeiro");return;}busy=true;java.util.ArrayList<Clip> snapshot=new java.util.ArrayList<>(clips);TextView report=status;new Thread(()->{java.util.ArrayList<java.io.File> files=new java.util.ArrayList<>();java.io.File result=null;try{for(int i=0;i<snapshot.size();i++){Clip c=snapshot.get(i);final int n=i+1;files.add(VideoExporter.clip(this,c.action,c.text,c.image,c.model,c.env,c.millis,c.audio,c.background,p->runOnUiThread(()->report.setText("Cena "+n+"/"+snapshot.size()+" • "+p+"%"))));}result=StoryJoin.join(this,files);VideoExporter.save(this,result);runOnUiThread(()->report.setText("História salva na galeria"));}catch(Exception e){runOnUiThread(()->report.setText("Erro: "+e.getMessage()));}finally{for(java.io.File f:files)f.delete();if(result!=null)result.delete();runOnUiThread(()->busy=false);}}).start();}
 boolean busy=false;
 void export(){if(busy)return;busy=true;String a=action.getSelectedItem().toString(),s=script.getText().toString();Bitmap im=image;int model=character.getSelectedItemPosition(),env=setting.getSelectedItemPosition(),seconds=new int[]{5,10,15,30}[duration.getSelectedItemPosition()];android.net.Uri voice=audioUri;status.setText("Renderizando...");new Thread(()->{try{VideoExporter.export(this,a,s,im,model,env,audioUri!=null?audioMillis:seconds*1000L,voice,background,p->runOnUiThread(()->status.setText("Processando "+p+"%")));runOnUiThread(()->status.setText("Vídeo salvo na galeria"));}catch(Exception e){runOnUiThread(()->status.setText("Erro: "+e.getMessage()));}finally{runOnUiThread(()->busy=false);}}).start();}
}
