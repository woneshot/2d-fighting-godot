shader_type canvas_item;

uniform sampler2D original_palette : filter_nearest;
uniform sampler2D alt_palette : filter_nearest;
// Порог для погрешностей компрессии (если PNG чистый, 0.01 достаточно)
uniform float threshold : hint_range(0.0, 1.0) = 0.01; 

void fragment() {
    vec4 current_color = texture(TEXTURE, UV);
    
    // Получаем ширину палитры
    vec2 tex_size = vec2(textureSize(original_palette, 0));
    float palette_width = tex_size.x;
    
    // Проходим по каждому цвету в оригинальной палитре
    for (float i = 0.5; i < palette_width; i += 1.0) {
        vec2 uv_lookup = vec2(i / palette_width, 0.5);
        vec4 orig_color = texture(original_palette, uv_lookup);
        
        // Если цвет пикселя совпадает с цветом из оригинальной палитры
        if (distance(current_color.rgb, orig_color.rgb) < threshold && current_color.a > 0.0) {
            vec4 alt_color = texture(alt_palette, uv_lookup);
            current_color.rgb = alt_color.rgb;
            break; // Цвет заменён, выходим из цикла
        }
    }
    
    COLOR = current_color;
}