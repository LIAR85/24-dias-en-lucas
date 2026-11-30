# 24 Días en Lucas
Aplicación móvil web en HTML/CSS/JavaScript, sin dependencias ni compilación. Incluye ilustraciones SVG locales, plan de 24 capítulos, preguntas originales, diario local, publicación selectiva y cielo comunitario.

## Prueba local
Desde esta carpeta ejecuta `npm run dev` y abre http://localhost:5173. No requiere npm install. Sin configuración, la comunidad solo muestra las publicaciones del mismo navegador.

## Supabase
1. Crea un proyecto y ejecuta `supabase.sql` en SQL Editor.
2. En Authentication habilita Anonymous Sign-ins. Configura CAPTCHA y límites de frecuencia antes de abrir el sitio públicamente (la interfaz actual no integra CAPTCHA).
3. En `public/config.js` coloca la URL y la clave pública anon/publishable, nunca service_role.
4. Prueba con dos navegadores diferentes: publica con nombre, anónimo, solo reflexión, solo respuesta y privado. Edita una publicación a privada para retirarla.
5. Netlify: importa el repositorio, sin comando de build y con directorio de publicación `public`. También puedes arrastrar la carpeta public a Netlify Drop.

## Privacidad y alcance
El diario y las respuestas privadas se guardan exclusivamente en localStorage. Solo se transmiten los campos seleccionados para compartir. El nombre es opcional salvo en modo con nombre. El identificador del propietario no se expone en la consulta pública; el anonimato es frente a participantes, no frente al administrador de BD. La identidad anónima depende del navegador; borrar sus datos puede impedir retirar publicaciones posteriormente. No hay sincronización de diario entre dispositivos ni moderación desde la interfaz. La comunidad se actualiza al abrirla o tocar Actualizar; no usa Realtime. No se incluye texto bíblico. Antes de producción, considera acceso restringido al grupo, moderación y CAPTCHA. El SQL y conexión remota requieren pruebas en tu proyecto. Todos los capítulos pueden abrirse para recuperar lecturas atrasadas. El calendario selecciona el día de diciembre en horario Monterrey.

## Ilustraciones
Las 24 tarjetas originales se incluyen optimizadas en `public/chapters/` en WebP, con sus marcos y títulos completos.
