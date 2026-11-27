package com.visionengine.studio;
import android.app.*;import android.os.*;import android.content.*;import android.graphics.*;import android.graphics.drawable.GradientDrawable;import android.view.*;import android.widget.*;
public class StudioActivity extends Activity {
 int bg=0xff101019, surface=0xff20202e, accent=0xff9475ff; LinearLayout page; Preview preview; EditText script; Spinner action,character,setting,duration; android.net.Uri audioUri; TextView status; Bitmap image;
 int dp(float n){return (int)(n*getResources().getDisplayMetrics().density);}
 GradientDrawable shape(int c,int r){GradientDrawable d=new GradientDrawable();d.setColor(c);d.setCornerRadius(dp(r));return d;}
 TextView label(String s,int size,int color){TextView t=new TextView(this);t.setText(s);t.setTextSize(size);t.setTextColor(color);return t;}
 void add(View v,int h){LinearLayout.LayoutParams p=new LinearLayout.LayoutParams(-1,h<0?h:dp(h));p.bottomMargin=dp(12);page.addView(v,p);}
 void button(String s,int color,Runnable run){TextView b=label(s,16,0xffffffff);b.setGravity(17);b.setBackground(shape(color,16));b.setOnClickListener(v->run.run());add(b,54);}
 public void onCreate(Bundle b){super.onCreate(b);getWindow().setStatusBarColor(bg);getWindow().setNavigationBarColor(bg);ScrollView scroll=new ScrollView(this);scroll.setFillViewport(true);page=new LinearLayout(this);page.setOrientation(1);page.setPadding(dp(20),dp(20),dp(20),dp(20));page.setBackgroundColor(bg);scroll.addView(page);setContentView(scroll);
 add(label("VISIONENGINE  /  STUDIO  0.3",13,accent),-2);TextView title=label("Crie sua próxima cena",26,0xffffffff);title.setTypeface(null,1);add(title,-2);add(label("PROJETO 01   •   VERTICAL 9:16",12,0xffaaaabd),-2);
 preview=new Preview();add(preview,320);
 add(label("ELENCO • 8 PERSONAGENS",12,accent),-2);
 character=picker(new String[]{"Vigilante","Caminhoneiro","Apresentadora","Misterioso","Investigador","Operário","Artista","Vilão"});
 setting=picker(new String[]{"Noite azul","Âmbar","Verde","Violeta"});
 duration=picker(new String[]{"5 segundos","10 segundos","15 segundos","30 segundos"});
 button("♫  Importar voz WAV / M4A",surface,()->{Intent i=new Intent(Intent.ACTION_OPEN_DOCUMENT);i.setType("audio/*");i.addCategory(Intent.CATEGORY_OPENABLE);startActivityForResult(i,8);});
 button("Usar voz automática Android",surface,()->{audioUri=null;status.setText("Voz automática PT-BR");});
 button("Usar personagem da biblioteca",surface,()->{image=null;});
 button("＋  Importar personagem",surface,()->{Intent i=new Intent(Intent.ACTION_OPEN_DOCUMENT);i.setType("image/*");i.addCategory(Intent.CATEGORY_OPENABLE);startActivityForResult(i,7);});
 add(label("DIREÇÃO DE CENA",12,accent),-2);action=new Spinner(this);action.setAdapter(new ArrayAdapter<String>(this,android.R.layout.simple_spinner_dropdown_item,new String[]{"Acenar","Caminhar","Parado"}));action.setBackground(shape(surface,12));add(action,48);
 script=new EditText(this);script.setTextColor(-1);script.setHintTextColor(0xffaaaabd);script.setHint("Escreva o diálogo da cena");script.setText("Tem alguém aí?");script.setPadding(dp(12),dp(8),dp(12),dp(8));script.setBackground(shape(surface,14));add(script,88);
 status=label("Voz PT-BR / áudio externo • MP4",13,0xffaaaabd);add(status,-2);
 button("▶  Exportar vídeo MP4",accent,()->export());
 }
 Spinner picker(String[] items){Spinner s=new Spinner(this);s.setAdapter(new ArrayAdapter<String>(this,android.R.layout.simple_spinner_dropdown_item,items));s.setBackground(shape(surface,12));add(s,48);return s;}
 protected void onActivityResult(int req,int result,Intent data){super.onActivityResult(req,result,data);if(req==8&&result==RESULT_OK&&data!=null){audioUri=data.getData();status.setText("Áudio externo selecionado");return;}if(req==7&&result==RESULT_OK&&data!=null){try{ImageDecoder.Source source=ImageDecoder.createSource(getContentResolver(),data.getData());image=ImageDecoder.decodeBitmap(source,(decoder,info,s)->{int w=info.getSize().getWidth(),h=info.getSize().getHeight();float scale=Math.min(1f,720f/Math.max(w,h));decoder.setTargetSize(Math.max(1,(int)(w*scale)),Math.max(1,(int)(h*scale)));decoder.setAllocator(ImageDecoder.ALLOCATOR_SOFTWARE);});}catch(Exception e){status.setText(e.getMessage());}}}
 class Preview extends View {Preview(){super(StudioActivity.this);} protected void onDraw(Canvas c){super.onDraw(c);c.save();c.scale(getWidth()/360f,getHeight()/640f);Scene.draw(c,(SystemClock.uptimeMillis()%5000)/1000f,action==null?"Acenar":action.getSelectedItem().toString(),script==null?"":script.getText().toString(),image,character==null?0:character.getSelectedItemPosition(),setting==null?0:setting.getSelectedItemPosition());c.restore();postInvalidateDelayed(42);}}
 boolean busy=false;
 void export(){if(busy)return;busy=true;String a=action.getSelectedItem().toString(),s=script.getText().toString();Bitmap im=image;int model=character.getSelectedItemPosition(),env=setting.getSelectedItemPosition(),seconds=new int[]{5,10,15,30}[duration.getSelectedItemPosition()];android.net.Uri voice=audioUri;status.setText("Renderizando...");new Thread(()->{try{VideoExporter.export(this,a,s,im,model,env,seconds,voice,p->runOnUiThread(()->status.setText("Processando "+p+"%")));runOnUiThread(()->status.setText("Vídeo salvo na galeria"));}catch(Exception e){runOnUiThread(()->status.setText("Erro: "+e.getMessage()));}finally{runOnUiThread(()->busy=false);}}).start();}
}
