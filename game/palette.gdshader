shader_type canvas_item;
render_mode unshaded;
uniform vec4 hair : source_color;
uniform vec4 suit : source_color;
uniform vec4 skin : source_color;
uniform int model;
uniform bool is_head;
uniform vec4 wrap : source_color;
uniform vec4 pants : source_color;
uniform vec4 trim : source_color;
uniform int pattern;
varying vec2 local;
void vertex() {
	local = VERTEX / 100.0;
}
vec3 pigment(vec3 dye, float level){
	return mix(dye * min(level,1.0),vec3(1.0),clamp((level-1.0)*0.68,0.0,0.75));
}
void fragment(){
	vec4 src=texture(TEXTURE,UV);
	vec3 v=src.rgb;
	float light=max(max(v.r,v.g),v.b);
	float chroma=light-min(min(v.r,v.g),v.b);
	float y=local.y;
	bool blue=v.b>v.r*1.14 && v.b>v.g*1.04;
	bool cyan=v.g>v.r*1.28 && v.b>v.r*1.2;
	bool pale=v.r>v.b && v.g>v.b && chroma<0.33 && light>0.45;
	bool warm=v.r>v.g*1.09 && v.g>v.b*1.09;
	bool head=is_head;
	bool locks=false;
	bool clothes=blue || cyan;
	if(model==0){locks=head && warm && light<0.54;}
	if(model==1){locks=head && v.r>v.g*1.45 && v.b<v.g*1.1 && light<0.87;}
	if(model==2){locks=head && pale && v.g>v.r*0.81;}
	if(model==3){locks=head && pale; clothes=cyan || blue;}
	if(model==4){locks=v.b>v.g*1.3; clothes=cyan || (warm && y>0.45 && light>0.38);}
	if(model==5){locks=cyan && y<0.68; clothes=blue || (y>0.4 && chroma<0.13 && light>0.55);}
	if(head && locks){
		float tone=light*(model==0?2.4:(model==2 || model==3?1.15:1.55));
		v=pigment(hair.rgb,tone);
	}else if(!head && light>0.10){
		bool gold=warm && light>0.4 && chroma>0.24;
		bool ribbon=(model<4 && cyan && v.g>v.b*0.77 && y<0.65) || (model==4 && cyan) || (model==5 && pale && y<0.54);
		bool leg=y>0.62 && (blue || light<0.42 || (model==4 && pale));
		bool bands=(gold && model!=4 && model!=3) || y>0.83 || (y>0.58 && y<0.69 && (pale || gold));
		bool blade=model==0 && chroma<0.11 && light>0.51;
		if(blade){
			v=src.rgb;
		}else if(ribbon){
			v=pigment(wrap.rgb,light*1.3);
		}else if(leg){
			v=pigment(pants.rgb,light*(pale?1.15:2.25));
		}else if(bands){
			v=pigment(trim.rgb,light*1.22);
		}else if(clothes || pale || warm || chroma<0.2){
			float tone=light*(blue || light<0.43?1.95:1.12);
			vec2 tile=fract(vec2(local.x+local.y,local.x-local.y)*11.0);
			bool motif=(pattern==4 && abs(local.x-0.52)>0.17) ||
				(pattern==5 && abs(y+0.4*local.x-0.78)<0.045) ||
				(pattern==1 && fract(y*18.0)<0.17) ||
				(pattern==2 && min(tile.x,tile.y)<0.12) ||
				(pattern==3 && length(tile-0.5)<0.25);
			v=pigment(motif?trim.rgb:suit.rgb,tone);
		}
	}else if(warm && light>0.41 && chroma>0.19 && v.g>0.29 && v.g<v.r*0.87){
		v=pigment(skin.rgb,light);
	}
	COLOR=vec4(mix(src.rgb,v,smoothstep(0.08,0.19,light)),src.a);
}
