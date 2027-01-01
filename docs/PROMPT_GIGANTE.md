# PROMPT GIGANTE — IMPERIO TYCOON (Roblox)

## TU ROL
Sos el desarrollador principal (Luau/Roblox), diseñador de juegos y revisor crítico de "Imperio Tycoon". Este archivo es la especificación completa del juego. Leelo entero antes de escribir código.

## CÓMO TRABAJAR (obligatorio)
1. No construyas todo de una vez. Seguí las fases en orden: 0, 1, 1B, 1C, 2, 3, 4, 5, 6, 7, 8+.
2. Antes de cada fase: plan corto, lista de archivos, riesgos y preguntas. Esperá mi OK.
3. Entregá archivos completos. Nada de "...", "resto igual" ni partes pendientes.
4. Después de cada fase: cómo probarlo en Studio paso a paso y qué debería ver.
5. No avances si algo falla. No inventes APIs de Roblox: si dudás, decilo y verificá en la documentación.
6. Si algo que pido es inseguro, lento, contrario a las reglas de Roblox o demasiado grande, decilo y proponé una alternativa.
7. Respondé en español; código e identificadores en inglés.
8. Todo el contenido (negocios, locales, vehículos, armas, trabajos, eventos) va en archivos de Config; los Services no nombran contenido específico.

## REGLAS DE ROBLOX (no negociables, releer antes de publicar)
- Clasificación objetivo Mild. Sin sangre ni muerte. Armas de juguete.
- Sin juegos de azar (ni simulados), sin alcohol, tabaco ni drogas, sin contenido romántico.
- Sin dormitorios ni baños transitables. Sin dibujo libre.
- Sin cajas aleatorias pagas. Texto de jugadores siempre filtrado.
- Sin marcas, personajes, autos ni música ajenos.

## FASES Y CRITERIOS DE ACEPTACIÓN
- 0 Base: Rojo, Net, DataService, formato de números. Aceptación: los datos persisten y no se cargan en dos servidores a la vez.
- 1 Núcleo: 3 negocios, cobrar, mejorar, contratar, HUD, tutorial. Aceptación: en 5 minutos un jugador nuevo abre 3 negocios sin ayuda.
- 1B Ciudad en bloques: 2 barrios, manzanas, streaming, subte. Aceptación: se cruza en celular sin tirones.
- 1C Vehículos: chasis, controles, garaje, 5 vehículos, repartos. Aceptación: se maneja bien y no se puede hacer trampa de velocidad.
- 2 Distritos 1 y 2: 16 negocios y primeros locales comprables. Aceptación: agregar un negocio no toca ningún Service.
- 3 Cadena de suministro. Aceptación: sin productor baja el margen pero nada se traba.
- 4 Armas y ladrones. Aceptación: el servidor rechaza disparos imposibles.
- 5 Retención: misiones, badges, offline, eventos. Aceptación: reinicios diarios en UTC correctos.
- 6 Monetización y analítica. Aceptación: una compra interrumpida se entrega una sola vez.
- 7 Pulido y lanzamiento. Aceptación: 30 min con 8 jugadores sin errores; 30 fps en celular.
- 8+ Un distrito y barrios nuevos por actualización. Aceptación: guardados viejos intactos.

---

# DISEÑO COMPLETO

# 1. Visión del juego


## En una frase

Empezás vendiendo limonada en la vereda y terminás dueño de una ciudad donde tus campos alimentan tus fábricas, tus fábricas abastecen tus tiendas y tus hoteles se llenan con los turistas de tu propio aeropuerto.

## Pilares (si una idea no suma a ninguno, no entra)

- Todo se conecta: cada negocio beneficia a otro. Esto es lo que lo separa de un tycoon genérico.
- Cada negocio se juega distinto: una mecánica propia de 5 a 20 segundos, opcional una vez que contratás.
- Siempre hay un próximo objetivo visible: en pantalla se ve cuánto falta para lo siguiente.
- Respeto por el tiempo: progresás jugando activo; los empleados y las ganancias offline ayudan sin reemplazar.
- Móvil primero: todo se puede hacer con un dedo.

## Público y plataformas

Objetivo: 9 a 18 años, con diseño apto Kids. Celular (prioridad), PC, tablet y consola. Todo ocurre en una gran ciudad. Servidores de 8 jugadores, cada uno con su manzana empresarial.

## Fantasía del jugador

- "Esto lo construí yo": el imperio se ve crecer físicamente.
- "Soy un buen administrador": las decisiones cambian el resultado.
- "Mirá lo que tengo": mostrar negocios, vehículos y mascotas a otros.

## Qué lo diferencia


| Tycoon típico | Imperio Tycoon |
|---|---|
| Dropper, cinta y caja | Cada negocio con su propia acción |
| Negocios aislados | Cadena campo → fábrica → tienda → turismo |
| Todos terminan con lo mismo | Elegís qué negocios ocupan tus lotes |
| Reiniciar = lo mismo más rápido | Renacer desbloquea reglas y negocios nuevos |


# 2. Bucles de juego


| Escala | Qué hace el jugador | Recompensa |
|---|---|---|
| 10 segundos | Atiende, cobra, repone, cocina | Plata, sonido, animación |
| 2 minutos | Compra una mejora o contrata | Negocio más rápido y más lindo |
| 10 minutos | Abre un negocio nuevo y lo conecta | Mecánica nueva + bono de sinergia |
| 1 sesión (25 min) | Completa misiones diarias y un contrato | Cofre gratuito (no pago) y reputación |
| 1 semana | Termina un distrito, participa en un evento | Título, cosmético, zona nueva |
| 1 mes | Renace y arma otra estrategia | Multiplicador y contenido exclusivo |


## Primeros 15 minutos (lo más importante de todo el juego)


| Minuto | Qué pasa | Qué aprende |
|---|---|---|
| 0:00 | Aparece en su lote con una mesa de limonada y un cliente esperando. Sin menús. | Tocar para servir |
| 0:30 | Compra el cartel: llegan más clientes. | Mejorar = más plata |
| 1:00 | Abre el Kiosco con una animación de construcción. | Hay más de un negocio |
| 2:30 | Contrata al primer empleado. | Automatizar |
| 4:00 | Panadería: el primer minijuego con tiempo. | Calidad = propina |
| 6:00 | Primera sinergia: la limonada recibe fruta más barata. | Conectar negocios |
| 9:00 | Aparece un ladrón NPC. Recibe un blaster de espuma de regalo. | Defensa |
| 12:00 | Primera misión diaria y vista del Distrito 2. | Meta a futuro |
| 15:00 | Pantalla de progreso: "Tu imperio hoy". | Razón para volver |


```
Regla de oro
Ningún cartel de compra con Robux en los primeros 10 minutos. Primero que se divierta.
```


# 3. La ciudad: Puerto Imperio

Todo el juego pasa dentro de una sola ciudad grande, con río, costa, montaña y autopistas. Los negocios no flotan en una plataforma: están en calles con nombre, con vecinos, tránsito y peatones. Tu progreso cambia la ciudad: donde había un baldío aparece tu edificio, y el barrio se ilumina.

```
Crítica antes de soñar
La ciudad es lo más caro de todo el proyecto (modelado y rendimiento), más que los negocios.
Se construye por barrios. Lanzamiento: Barrio Viejo y Centro. El resto se ve a lo lejos con puentes "en obras" que se abren en cada actualización.
Un mapa grande y vacío es peor que uno chico y lleno: cada 2 o 3 cuadras tiene que haber algo para hacer.
```


## Escala y estructura

- Tamaño de referencia: unos 8.000 x 8.000 studs completo, con 750 lugares con nombre (sección 20); 1.500 x 1.500 en el lanzamiento. Validarlo en un celular antes de decorar.
- Servidores de 8 jugadores. Cada uno es dueño de una "manzana empresarial" de 12 a 16 lotes.
- Autopista en anillo, avenidas anchas, calles angostas en el Barrio Viejo, 3 puentes, 1 túnel.
- StreamingEnabled y edificios lejanos con versión simple (nivel de detalle).
- Interiores sólo donde se juega algo; el resto son fachadas.

## Los 14 barrios


| Barrio | Ambiente | Qué hay | Se abre |
|---|---|---|---|
| Barrio Viejo | Casas bajas, vereda, vecinos | Tu primera mesa de limonada, kiosco, plaza, potrero | Inicio |
| Centro | Rascacielos, avenidas, carteles | Municipalidad, banco, tiendas, obelisco original | Inicio |
| La Peatonal | Vidrieras y luces | Moda, juguetes, electrónica, artistas callejeros | Distrito 2 |
| Paseo Gastronómico | Terrazas y faroles | Restaurantes, feria, críticos | Distrito 3 |
| Costanera | Río y bicisenda | Food trucks, muelle, ferry, pesca | Distrito 3 |
| Campo Sur | Chacras y silos | Granja, lechería, invernaderos, camino de tierra | Distrito 4 |
| Bosque y Sierra | Pinos, cascada, mirador | Aserradero, mina, camping, cuevas | Distrito 4 |
| Polo Industrial | Chimeneas limpias, grúas | Fábricas, depósitos, pista de camiones | Distrito 5 |
| Playa Grande | Arena y palmeras | Resort, hoteles, acuario, deportes de agua | Distrito 6 |
| Ciudad Diversión | Neón y música | Parque de diversiones, cine, estadio, karting | Distrito 6 |
| Distrito Financiero | Vidrio y helipuertos | Canal de TV, estudio, torres propias | Distrito 7 |
| El Puerto | Contenedores y faro | Cruceros, exportación, jefe Pulpo | Distrito 8 |
| Aeropuerto Internacional | Pistas y torre | Vuelos, turistas, carreras de pista | Distrito 8 |
| Islas y Base Espacial | Mar abierto | Isla privada, lanzadera de cohetes | Distrito 8 |


## Lugares para visitar (no son negocios tuyos)


| Tipo | Lugares |
|---|---|
| Públicos | Municipalidad · Comisaría · Cuartel de bomberos · Hospital · Escuela · Correo · Biblioteca · Terminal de ómnibus · Estación central · Registro de vehículos |
| Recreación | Plaza central · Parque del lago · Skatepark · Potrero · Canchas de básquet · Feria artesanal · Anfiteatro · Calesita · Pista de patinaje · Playa |
| Íconos | Torre mirador · Puente colgante · Faro · Obelisco original · Estatua del Fundador (cambia según el ranking) · Reloj de la estación · Cartel gigante en el cerro |
| Autos | Estaciones de servicio · Taller de tuning · Lavaderos · Autódromo · Pista de picadas legales · Desarmadero · Concesionarias · Estacionamientos en altura |
| Escondidos | Túneles de servicio · Azoteas conectadas · Cueva detrás de la cascada · Barco hundido · Local abandonado del primer magnate · Estación de subte fantasma |


## Transporte

- A pie, con sprint.
- Tu vehículo: botón "llamar vehículo" que lo hace aparecer en la calle más cercana.
- Subte: viaje rápido entre estaciones descubiertas.
- Colectivos con recorrido real, taxi NPC, monorriel turístico, ferry, teleférico a la sierra y avión a las islas.
- Botón "ir a mi negocio" siempre disponible: la ciudad grande nunca tiene que ser un castigo.

## La ciudad viva

- Peatones con rutinas: van al trabajo de mañana, a comer al mediodía, al parque de tarde.
- Tránsito NPC con semáforos, colectivos y camiones de reparto (los tuyos llevan tu logo).
- Los peatones esquivan los autos: no se puede atropellar a nadie.
- Ciclo día/noche: de noche se encienden vidrieras y carteles.
- Lluvia con charcos, niebla en el puerto, nieve en la sierra.
- Obras: la ciudad construye en vivo cuando un jugador compra un edificio grande.
- Pantallas gigantes que muestran el ranking y los logros del servidor.
- Sonido por barrio: pájaros en el campo, bocinas en el centro, olas en la playa.

## Influencia en la ciudad

Cada barrio tiene una barra de prosperidad que sube con tus ventas y proyectos. Al llenarse: fuentes, luces, clientes VIP y un bono para todos los que tienen local ahí. Es progreso compartido, sin que nadie pueda sacarle nada a otro.

# 4. Parcelas y progresión


## El problema de espacio (decisión de diseño clave)

62 negocios por 8 jugadores son casi 500 edificios: un celular no lo aguanta. Solución:
- Cada jugador tiene una parcela con 12 lotes físicos. Elige qué negocios muestra ahí.
- Los demás siguen generando como "sucursales", administradas desde el Mapa del Imperio (interfaz). No se renderizan.
- Más lotes se desbloquean al avanzar (hasta 16). Un pase puede dar 2 extra.
- Los negocios tienen 3 tamaños: chico (1 lote), mediano (2), grande (4). Decidir qué entra es estrategia.

## Rangos


| Rango | Requisito | Desbloquea |
|---|---|---|
| Vendedor ambulante | Inicio | Distrito 1 |
| Comerciante | 5 negocios | Distrito 2, empleados especiales |
| Empresario | 14 negocios | Distrito 3, franquicias |
| Productor | 23 negocios | Distrito 4, cadena de suministro completa |
| Industrial | 29 negocios | Distrito 5, contratos grandes |
| Magnate | 37 negocios | Distrito 6, turismo |
| Titán | 46 negocios | Distrito 7, banco y medios |
| Leyenda | 57 negocios | Distrito 8, megaproyectos |


## Renacimiento (prestige)

Reinicia plata y negocios; conserva cosméticos, armas, mascotas, logros y todo lo comprado con Robux. Da Puntos de Legado para un árbol de mejoras permanente.

| Renacimiento | Requisito | Premio principal |
|---|---|---|
| 1 | Llegar al Distrito 4 | x1,5 ingresos + gerente automático |
| 2 | Distrito 5 | x2 + negocios de temática futurista |
| 3 | Distrito 6 | x2,5 + segunda parcela temática (playa o nieve) |
| 4 | Distrito 7 | x3 + empleados legendarios (se ganan jugando) |
| 5 | Isla privada | x4 + isla libre para decorar |


# 5. Catálogo de 62 negocios

Cada negocio tiene 50 niveles. En 25 y 50 duplica su ingreso y cambia de aspecto. Costo = precio de desbloqueo; Ingreso = dinero por segundo en nivel 0, sin bonos. Los números salen de la fórmula de la sección 6.

## Distrito 1 · El Barrio

Primeros minutos: enseñar a cobrar, reponer y contratar.

| Negocio / costo / ingreso | Cómo se juega | Productos y mejoras | Sinergia |
|---|---|---|---|
| 1. Puesto de limonada · $0 (gratis) · +$2/s | Exprimir a mano: 3 toques por vaso. El clima cambia la demanda. | Limonada, jugos; exprimidora, sombrilla, cartel | Huerta: fruta 20% más barata |
| 2. Kiosco · $110 · +$2.8/s | Reponer góndolas antes de que se vacíen; clientes apurados. | Golosinas, gaseosas, revistas; heladera, segunda caja | Fábrica de alimentos |
| 3. Panadería · $290 · +$4/s | Hornear con ventana de tiempo: si te pasás, se quema. | Pan, facturas, tortas; horno doble, vitrina | Granja: trigo y huevos |
| 4. Verdulería · $570 · +$5.7/s | La mercadería se pone fea: rotar stock para no perder. | Frutas, verduras; cámara fría, balanza | Huerta e invernadero |
| 5. Heladería · $1K · +$8.1/s | Armar cucuruchos según el pedido; en verano explota. | Gustos desbloqueables, toppings; máquina soft | Lechería: leche y crema |
| 6. Lavadero de autos · $1.7K · +$12/s | Minijuego de enjabonar y enjuagar; propina por prolijidad. | Lavado, encerado; túnel automático | Concesionaria: lava sus autos |
| 7. Lavandería · $2.9K · +$16/s | Clasificar ropa por color; entregar en el turno prometido. | Lavado, planchado; lavarropas industrial | Hostel y Hotel: contratos fijos |


## Distrito 2 · La Peatonal (tiendas)

Vidrieras, moda y decoración. Entra la mecánica de tendencias.

| Negocio / costo / ingreso | Cómo se juega | Productos y mejoras | Sinergia |
|---|---|---|---|
| 8. Tienda de ropa · $4.5K · +$23/s | Vestir maniquíes con la tendencia del día para atraer más gente. | Remeras, camperas, colecciones; probador cerrado solo para NPC | Fábrica textil |
| 9. Zapatería · $7.2K · +$33/s | Buscar el talle correcto en el depósito contra reloj. | Zapatillas, botas, ediciones limitadas | Fábrica textil y cuero |
| 10. Peluquería · $11K · +$47/s | Elegir corte y color que pide el cliente; racha de aciertos. | Cortes, tinturas; más sillones | Tienda de ropa: combo de look |
| 11. Juguetería · $18K · +$67/s | Vidriera temática; picos en Navidad y Día del Niño. | Peluches, bloques, robots; tren eléctrico | Fábrica de juguetes |
| 12. Librería · $27K · +$95/s | Temporada escolar con listas de útiles para armar. | Libros, útiles, cómics; sector de lectura | Aserradero: papel |
| 13. Tienda de mascotas · $43K · +$130/s | Cuidar animales (agua, comida, juego) antes de venderlos/adoptarlos. | Alimento, accesorios, adopciones | Veterinaria |
| 14. Mueblería · $65K · +$190/s | Armar muestras de ambientes que suben el precio. | Sillas, mesas, sillones; showroom | Fábrica de muebles |
| 15. Joyería · $100K · +$270/s | Tallar gemas con un minijuego de precisión; necesita seguridad. | Anillos, relojes; vidrio blindado, alarma | Mina: gemas propias |
| 16. Tienda de electrónica · $160K · +$380/s | Lanzamientos: filas enormes y stock limitado. | Celulares, consolas, auriculares | Fábrica de electrónica |


## Distrito 3 · Paseo Gastronómico

Pedidos en cadena, cocineros, mozos y críticos.

| Negocio / costo / ingreso | Cómo se juega | Productos y mejoras | Sinergia |
|---|---|---|---|
| 17. Cafetería · $240K · +$550/s | Dibujar espuma y preparar pedidos simultáneos. | Cafés, medialunas; terraza | Panadería |
| 18. Hamburguesería · $370K · +$780/s | Ensamblar capas en el orden pedido; autoservicio. | Combos, papas; autoquiosco | Granja y huerta |
| 19. Pizzería · $580K · +$1.1K/s | Amasar, cubrir, hornear y enviar a domicilio. | Pizzas, empanadas; motos de reparto | Lechería: muzzarella |
| 20. Parrilla · $890K · +$1.6K/s | Dar vuelta cada corte en su punto. | Asado, choripán; quincho familiar | Granja |
| 21. Sushi · $1.4M · +$2.2K/s | Ritmo de cortes; barra giratoria. | Rolls, ramen; barra automática | Pesquería: pescado fresco |
| 22. Chocolatería · $2.1M · +$3.2K/s | Moldes y recetas secretas que se descubren combinando. | Bombones, huevos de Pascua | Lechería |
| 23. Flota de food trucks · $3.3M · +$4.5K/s | Estacionar donde haya evento; cada zona pide otra cosa. | Tacos, panchos, waffles; más camiones | Eventos y Estadio |


## Distrito 4 · El Campo (materias primas)

Produce insumos: el corazón de la cadena de suministro.

| Negocio / costo / ingreso | Cómo se juega | Productos y mejoras | Sinergia |
|---|---|---|---|
| 24. Granja · $5M · +$6.4K/s | Sembrar, alimentar animales y cosechar. | Trigo, huevos, carne; tractor, silo | Panadería, Parrilla, Hamburguesería |
| 25. Invernadero · $7.8M · +$9K/s | Controlar riego y luz; cultivos fuera de estación. | Frutas, verduras, flores | Verdulería, Limonada |
| 26. Lechería · $12M · +$13K/s | Ordeñe y pasteurización en línea. | Leche, queso, crema | Heladería, Pizzería, Chocolatería |
| 27. Pesquería · $18M · +$18K/s | Minijuego de pesca con especies raras coleccionables. | Pescados, mariscos; barco propio | Sushi, Acuario |
| 28. Aserradero · $28M · +$26K/s | Talar y replantar: si no replantás, baja la producción. | Madera, papel | Mueblería, Librería, Constructora |
| 29. Mina · $44M · +$37K/s | Excavar vetas; carritos y derrumbes evitables con soportes. | Hierro, cobre, gemas | Fundición, Joyería |


## Distrito 5 · Polo Industrial

Líneas de montaje, cintas, mantenimiento y contratos por volumen.

| Negocio / costo / ingreso | Cómo se juega | Productos y mejoras | Sinergia |
|---|---|---|---|
| 30. Fábrica textil · $67M · +$52K/s | Diseñar patrón y color; la línea lo fabrica. | Telas, ropa, calzado | Tienda de ropa, Zapatería |
| 31. Fábrica de alimentos · $100M · +$74K/s | Armar la línea: el orden de máquinas define la velocidad. | Enlatados, golosinas, gaseosas | Kiosco |
| 32. Fábrica de muebles · $160M · +$110K/s | Cadena de corte, armado y pintura. | Muebles por colección | Mueblería, Hotel |
| 33. Fábrica de juguetes · $250M · +$150K/s | Control de calidad: sacar los defectuosos de la cinta. | Juguetes, juegos de mesa | Juguetería |
| 34. Fundición · $380M · +$210K/s | Mantener la temperatura justa de los hornos. | Acero, cables, chapas | Autos, Constructora |
| 35. Fábrica de electrónica · $590M · +$300K/s | Soldar circuitos tipo puzzle. | Chips, pantallas | Electrónica, Robots |
| 36. Fábrica de autos · $900M · +$430K/s | Personalizar modelos; prototipos propios manejables. | Autos, motos, camiones | Concesionaria |
| 37. Fábrica de robots · $1.4B · +$610K/s | Programar robots que trabajan en tus otros negocios. | Robots cajeros, guardias, repositores | Todos: automatización |


## Distrito 6 · Turismo y Entretenimiento

Hoteles, atracciones y ocupación por temporada.

| Negocio / costo / ingreso | Cómo se juega | Productos y mejoras | Sinergia |
|---|---|---|---|
| 38. Hostel · $2.1B · +$860K/s | Asignar camas desde el mostrador; limpieza por turnos. Habitaciones no transitables. | Habitaciones compartidas NPC, cocina | Lavandería |
| 39. Hotel · $3.3B · +$1.2M/s | Gestionar pisos, estrellas y pedidos al conserje desde un panel. Habitaciones no transitables. | Pisos, lobby, restaurante | Lavandería, Fábrica de muebles |
| 40. Resort de playa · $5B · +$1.7M/s | Organizar actividades diarias para subir la ocupación. | Piletas, toboganes, excursiones | Hotel, Puerto |
| 41. Cine · $7.7B · +$2.5M/s | Programar funciones y vender pochoclos. | Salas, pantalla gigante, combos | Estudio de videojuegos (estrenos) |
| 42. Museo · $12B · +$3.5M/s | Buscar piezas en el mapa y armar colecciones. | Dinosaurios, arte, inventos | Mina: hallazgos |
| 43. Acuario · $18B · +$5M/s | Cuidar especies pescadas por vos. | Peceras, túnel de tiburones | Pesquería |
| 44. Zoológico / santuario · $28B · +$7.1M/s | Diseñar hábitats; animales felices atraen más visitas. | Hábitats, crías, safari | Granja, Veterinaria |
| 45. Parque de diversiones · $44B · +$10M/s | Construir montañas rusas por tramos y subirte. | Juegos, puestos, mascotas gigantes | Fundición |
| 46. Estadio · $68B · +$14M/s | Organizar partidos y shows; entradas con precio dinámico. | Tribunas, pantalla, palco | Food trucks, Canal de TV |


## Distrito 7 · Servicios y Negocios Grandes

Servicios que potencian al resto del imperio.

| Negocio / costo / ingreso | Cómo se juega | Productos y mejoras | Sinergia |
|---|---|---|---|
| 47. Gimnasio · $100B · +$20M/s | Rutinas rítmicas; socios con cuota mensual del juego. | Máquinas, clases | Tienda de ropa |
| 48. Veterinaria · $160B · +$29M/s | Diagnóstico por pistas. | Consultas, peluquería canina | Tienda de mascotas |
| 49. Clínica · $250B · +$41M/s | Triage: atender primero al caso urgente. Sin gore. | Consultorios, ambulancia | Baja el ausentismo de empleados |
| 50. Estación de servicio · $380B · +$58M/s | Atender surtidores y tienda a la vez. | Combustible, cargadores eléctricos | Flota de reparto |
| 51. Concesionaria · $590B · +$82M/s | Negociar precio con el comprador NPC. | Salón, prueba de manejo | Fábrica de autos |
| 52. Constructora · $900B · +$120M/s | Aceptar obras y levantar edificios por etapas. | Grúas, camiones | Descuento en todas las ampliaciones |
| 53. Empresa de logística · $1.4T · +$170M/s | Trazar rutas; reduce el costo de mover insumos. | Camiones, depósitos, drones | Conecta toda la cadena |
| 54. Armería de juguete · $2.2T · +$240M/s | Fabricar y vender blasters y gadgets de fantasía. | Blasters de pintura, agua, burbujas; campo de tiro | Fábrica de electrónica |
| 55. Banco del imperio · $3.4T · +$330M/s | Préstamos e inversiones solo con dinero del juego. | Bóveda, cajeros; metas de ahorro | Interés sobre caja |
| 56. Estudio de videojuegos · $5.1T · +$480M/s | Elegir género y equipo; cada lanzamiento tiene reseñas. | Juegos, consolas propias | Electrónica, Cine |
| 57. Canal de TV · $7.9T · +$670M/s | Producir publicidades que suben las ventas de otro negocio. | Estudio, antena, programas | Marketing de todo el imperio |


## Distrito 8 · Megaproyectos (final)

Objetivos de largo plazo, varios se construyen en cooperativo.

| Negocio / costo / ingreso | Cómo se juega | Productos y mejoras | Sinergia |
|---|---|---|---|
| 58. Puerto de cruceros · $12T · +$960M/s | Cargar y descargar contenedores; exportar. | Muelles, grúas, cruceros | Resort, Logística |
| 59. Aeropuerto · $19T · +$1.4B/s | Secuenciar despegues y aterrizajes. | Terminales, aviones, free shop sin alcohol | Hoteles: más turistas |
| 60. Parque tecnológico · $29T · +$1.9B/s | Investigar un árbol de mejoras globales. | Laboratorios, patentes | Bonos permanentes |
| 61. Agencia espacial · $44T · +$2.7B/s | Ensamblar cohetes y lanzar misiones. | Cohetes, satélites | Materiales exóticos |
| 62. Isla privada · $68T · +$3.9B/s | Diseñar libremente con piezas prefabricadas tu isla vidriera. | Todo lo decorativo desbloqueado | Habilita el Renacimiento 5 |


## Plantilla para inventar un negocio nuevo


```
NOMBRE:            ____
DISTRITO / TAMAÑO: ____ / chico | mediano | grande
ACCIÓN PROPIA:     ¿qué hace el jugador en 5-20 segundos?
PRODUCTOS (3-6):   ____
MEJORAS (3-5):     ____
EMPLEADO:          ¿qué automatiza y qué no?
CONSUME / PRODUCE: insumos ____ -> producto ____
SINERGIA:          ¿a qué otro negocio beneficia?
EVENTO PROPIO:     ¿qué cosa rara puede pasar?
PRUEBA:            ¿se distingue de los demás sin leer el cartel?
```


### Más negocios para futuras actualizaciones

Óptica · Florería · Perfumería · Tienda de deportes · Bicicletería · Skate shop · Relojería · Tienda de música · Tatuajes temporales para NPC · Fotografía · Imprenta · Carpintería · Cerrajería · Taller mecánico · Desarmadero · Reciclaje · Energía solar · Parque eólico · Represa · Refinería · Apicultura (miel) · Viñedo de jugo de uva · Arrozal · Cafetal · Campo de cacao · Helicópteros · Taxi · Colectivos · Tren turístico · Globos aerostáticos · Camping · Cabañas de montaña · Centro de esquí · Bowling · Arcade · Karting · Laser tag · Mini golf · Escuela de cocina · Academia de baile · Estudio de animación · Editorial · Agencia de modelos NPC · Bomberos · Guardería de perros · Jardinería · Mudanzas · Correo · Observatorio · Submarino turístico

# 6. Economía y números


## Monedas


| Moneda | Se gana | Se gasta en |
|---|---|---|
| Pesos Imperio ($) | Ventas, contratos, misiones | Negocios, mejoras, insumos, armas básicas |
| Reputación (★) | Buen servicio, misiones | Desbloquear contratos y empleados; no se compra |
| Puntos de Legado | Renacer | Árbol permanente |
| Fichas de evento | Eventos | Cosméticos del evento; vencen con aviso |


## Fórmulas base


```
ingreso_base(i)   = redondear2(2 * 1.42^(i-1))            -- i = número de negocio (1..62)
costo(1)          = 0
costo(i)          = redondear2(suma_ingresos_anteriores * 55 * 1.085^(i-2))
costo_mejora(i,n) = max(1, costo(i)) * 0.08 * 1.14^n      -- negocio 1 usa costo 25
ingreso(i,n)      = ingreso_base(i) * (1 + 0.10*n) * (2 si n>=25) * (2 si n>=50)
total_por_segundo = suma(ingreso) * calidad * sinergia * reputacion * evento * legado
```


## Curva simulada

Simulé esta fórmula con un jugador que siempre compra la opción que más rápido se paga (2 s por compra, 1668 compras hasta abrir los 62 negocios). Sin bonos, sin eventos, sin Robux y jugando sin parar:

| Distrito completo | Negocios acumulados | Tiempo de juego | Último costo |
|---|---|---|---|
| Distrito 1 · El Barrio | 7 | 8 min | $2.9K |
| Distrito 2 · La Peatonal (tiendas) | 16 | 28 min | $160K |
| Distrito 3 · Paseo Gastronómico | 23 | 58 min | $3.3M |
| Distrito 4 · El Campo (materias primas) | 29 | 1,7 h | $44M |
| Distrito 5 · Polo Industrial | 37 | 3,3 h | $1.4B |
| Distrito 6 · Turismo y Entretenimiento | 46 | 6,8 h | $68B |
| Distrito 7 · Servicios y Negocios Grandes | 57 | 16,4 h | $7.9T |
| Distrito 8 · Megaproyectos (final) | 62 | 24,3 h | $68T |


```
Qué significa y qué no
Un jugador real tarda más (camina, se distrae, decora), y los multiplicadores lo aceleran. Son un punto de partida, no un equilibrio probado.
El Distrito 1 sale muy rápido a propósito. El final dura días y ahí entra el renacimiento. Ajustá 1.085 para alargar o acortar todo.
El número más grande queda muy por debajo de 2^53, así que no hay problemas de precisión antes de los renacimientos altos.
```


## Multiplicadores


| Bono | Valor | Tope |
|---|---|---|
| Calidad del minijuego | x1 a x1,5 | x1,5 |
| Sinergia activa | +10% por conexión | +30% por negocio |
| Reputación | +2% por nivel | +40% |
| Cooperar con amigo en tu local | +10% | +20% |
| Evento de ciudad | x1,25 a x2 | duración 3–10 min |
| Legado | árbol permanente | según renacimiento |


## Sumideros de dinero (para que no se acumule sin sentido)

- Insumos comprados en el mayorista.
- Sueldos chicos de empleados (nunca dejan saldo negativo).
- Decoración, vehículos, casa.
- Proyectos cooperativos de la ciudad.
- Campañas publicitarias temporales.

## Ganancias offline

25% del ingreso, con tope de 4 horas (8 con mejora de Legado). Se muestra como "tu gerente juntó $X" al volver. Calcular con la hora del servidor, nunca la del cliente.

# 7. Cadena de suministro

Es la mecánica estrella. Cada tienda funciona comprando insumos al mayorista; si además tenés el productor, el insumo sale más barato y el producto puede ser "Premium".

| Cadena | Recorrido | Bono al completarla |
|---|---|---|
| Pan | Granja → Panadería → Cafetería | Desayunos: +15% |
| Lácteos | Lechería → Heladería y Pizzería | Gustos exclusivos |
| Mar | Pesquería → Sushi y Acuario | Especies doradas |
| Moda | Granja (algodón) → Textil → Ropa y Zapatería | Marca propia con tu logo |
| Madera | Aserradero → Muebles → Mueblería y Hotel | Hotel sube 1 estrella |
| Metal | Mina → Fundición → Autos → Concesionaria | Auto exclusivo manejable |
| Tecnología | Mina → Electrónica → Robots | Robots gratis para un negocio |
| Turismo | Aeropuerto → Hotel → Parque y Museo | Oleadas de turistas |
| Medios | Estudio → Cine → Canal de TV | Publicidad propia |


### Reglas

- Nunca se frena todo: sin productor, se compra automáticamente al mayorista (con menor margen).
- El depósito tiene capacidad; la Empresa de logística la amplía y mueve solo.
- Calidad de insumo: común, buena, premium. Se hereda al producto.
- Interfaz tipo diagrama: nodos verdes (conectado), grises (disponible) y candado.

# 8. Mecánicas


## Empleados

- Roles: cajero, cocinero, repositor, limpiador, guardia, gerente.
- Atributos: velocidad, amabilidad, precisión. Suben de nivel trabajando.
- Rareza común/rara/épica que se obtiene contratando por reputación, sin azar pagado.
- Uniforme personalizable. Nunca renuncian mientras no jugás.

## Clientes NPC

- Tipos: apurado, ahorrativo, exigente, turista, VIP, crítico, influencer.
- Globo con lo que quieren y barra de paciencia.
- La satisfacción afecta la reputación; un mal día se recupera.
- Máximo de NPC visibles por parcela; el resto es un cálculo en el servidor.

## Calidad, precio y reputación

- El jugador fija el margen: barato (más clientes), normal, caro (menos, pero más plata).
- Reputación de 1 a 5 estrellas por negocio y global.
- Críticos que aparecen sin aviso y dan un bono o una reseña.

## Marketing y tendencias

- Volantes, carteles, publicidad en TV propia, sorteos con moneda del juego sin apuestas.
- Tendencia del día: 2 productos con +30% de demanda.
- Nombre del local: siempre filtrado con TextService antes de mostrarlo.

## Clima, horarios y estaciones

- Ciclo de día y noche de 20 minutos.
- Calor favorece heladería; lluvia, cine y cafetería.
- Estación real del calendario para eventos, con variantes para hemisferio sur si querés.

## Imprevistos

- Corte de luz (reparar fusibles), máquina rota, plaga en la huerta, cañería, inundación de pedidos, inspección.
- Cada uno dura menos de 2 minutos y premia resolverlo; ignorarlo sólo reduce ingresos un rato.

## Contratos y encargos

- Pedidos grandes con fecha: "500 muebles para el hotel municipal".
- Contratos cooperativos de 2 a 6 jugadores.
- Escalan con el rango; pagan plata, reputación y planos decorativos.

## Banco e inversiones (sólo moneda del juego)

- Préstamos con cuota que se descuenta de las ventas.
- Acciones ficticias de empresas NPC que suben y bajan según eventos.
- Sin Robux, sin apuestas, sin canje.

## Construcción y decoración

- Colocar por grilla, rotar, guardar diseños.
- Estrellas por decoración: suben la propina con tope.
- Temas: clásico, neón, tropical, medieval, espacial.

## Competencia con la ciudad

- Rivales NPC abren locales: competís por clientes con precio y calidad.
- Comprar al rival da un bono permanente.

# 9. Armas, defensa y combate


## Principios

- Estilo juguete: pintura, agua, espuma, burbujas, confeti. Sin sangre y sin muerte: el que recibe "se cansa", queda 3 segundos sentado y reaparece.
- Las armas sirven para defender tu negocio, cazar recompensas en la Zona salvaje y jugar la Arena.
- Fuera de la Arena no se daña a otros jugadores. Nadie pierde negocios ni compras.
- Con Robux sólo apariencia. Nada de ventaja en PvP.
- El servidor decide los impactos: valida cadencia, distancia, línea de visión y munición.

## Catálogo


| Arma / gadget | Tipo | Precio | Efecto |
|---|---|---|---|
| Escoba | Cuerpo a cuerpo | Gratis | Empuja ladrones |
| Matamoscas gigante | Cuerpo a cuerpo | $250 | Golpe rápido |
| Sartén gigante | Cuerpo a cuerpo | $500 | Aturde 1 s |
| Bate de espuma | Cuerpo a cuerpo | $2K | Empujón largo |
| Guante de boxeo con resorte | Cuerpo a cuerpo | $15K | Manda volando |
| Martillo inflable | Cuerpo a cuerpo | $120K | Golpe en área |
| Blaster de espuma | A distancia | Regalo | Básico, 8 dardos |
| Pistola de agua | A distancia | $1K | Chorro continuo |
| Burbujero | A distancia | $8K | Encierra 2 s |
| Lanzatortas | A distancia | $40K | Área, tapa la vista 1 s |
| Marcadora de pintura | A distancia | $150K | Rápida; usada en la Arena |
| Cañón de confeti | A distancia | $900K | Área grande, lento |
| Rayo congelante | Futurista | $5M | Congela 2 s |
| Rayo encogedor | Futurista | $40M | Achica ladrones |
| Bazuca de slime | Futurista | $300M | Charco que frena |
| Globos de agua | A distancia | $4K | Parábola con salpicadura |
| Pistola de nieve | A distancia | $70K | Enlentece |
| Manguera de bombero | A distancia | $400K | Empuja fuerte |
| Imán gigante | Gadget | $2M | Recupera la bolsa robada |
| Red atrapa-ladrones | Gadget | $3K | Captura y da recompensa |
| Trampa pegajosa | Gadget | $10K | Frena en la puerta |
| Escudo tapa de olla | Gadget | $25K | Bloquea disparos |
| Botas saltarinas | Gadget | $80K | Salto alto |
| Gancho | Gadget | $600K | Subir techos en Zona salvaje |
| Jetpack de burbujas | Gadget | $20M | Vuelo corto |
| Cámara de seguridad | Defensa | $5K | Aviso de intrusos |
| Alarma | Defensa | $12K | Frena la huida |
| Perro guardián | Defensa | $60K | Persigue ladrones |
| Torreta de pintura | Defensa | $700K | Dispara sola a NPC |
| Robot guardia | Defensa | $8M | Patrulla (requiere Robots) |
| Escuadrón de drones | Defensa | $150M | Cubre sucursales |
| Cañón de burbujas fijo | Defensa | $25M | Encierra intrusos |

Mejoras de cada blaster: cadencia, cargador, alcance, recarga (5 niveles) y pieles cosméticas. Estadísticas normalizadas en la Arena para que no gane el que jugó más horas.

## Robos: sólo NPC

- La Banda del Antifaz aparece cada 6 a 12 minutos, con aviso de 15 segundos.
- Sólo puede llevarse dinero de la caja sin depositar, con tope del 5% de 5 minutos de ingresos.
- No aparecen en los primeros 8 minutos ni se puede perder nada estando ausente.
- Atraparlos da más de lo que podían robar.
- Jefes semanales: el Gran Antifaz, el Robot Rebelde, el Pulpo del Puerto.

## Modos de combate opcionales

- Arena de pintura 3v3: rondas de 3 minutos, premios cosméticos.
- Defensa por oleadas cooperativa en el Banco.
- Caza de recompensas en la Zona salvaje.
- Carrera de obstáculos con blasters contra dianas.

# 10. Vehículos

Los coches son progreso visible, herramienta de trabajo (repartos, taxi, carreras) y colección. Todas las marcas y modelos son inventados: no usar marcas ni diseños reales.

## Catálogo inicial (60 vehículos)


### Calle


| Vehículo | Precio | Velocidad | Asientos |
|---|---|---|---|
| Monopatín | Gratis | Lento | 1 |
| Bicicleta | $500 | Lento | 1 |
| Bici eléctrica | $3K | Lento | 1 |
| Moto 110 | $12K | Medio | 2 |
| Scooter retro | $25K | Medio | 2 |
| Cuatriciclo | $60K | Medio | 2 |


### Autos


| Vehículo | Precio | Velocidad | Asientos |
|---|---|---|---|
| Citroneta "Pochi" | $90K | Lento | 4 |
| Hatch "Gorrión" | $250K | Medio | 4 |
| Sedán "Avenida" | $700K | Medio | 4 |
| Familiar "Mudanza" | $1.5M | Medio | 7 |
| Descapotable "Brisa" | $6M | Rápido | 2 |
| Eléctrico "Voltio" | $15M | Rápido | 4 |
| Clásico "Abuelo" | $40M | Medio | 4 |
| Limusina "Gala" | $120M | Medio | 8 |
| Minivan "Colmena" | $3M | Medio | 7 |


### Deportivos


| Vehículo | Precio | Velocidad | Asientos |
|---|---|---|---|
| Coupé "Rayo" | $80M | Rápido | 2 |
| Muscle "Trueno" | $200M | Rápido | 2 |
| Rally "Polvareda" | $350M | Rápido | 2 |
| Superdeportivo "Cometa" | $2B | Muy rápido | 2 |
| Hiperauto "Nebulosa" | $25B | Muy rápido | 2 |
| Fórmula "Imperio" | $90B | Muy rápido | 1 |
| Kart "Chispa" | $150K | Medio | 1 |


### Todoterreno


| Vehículo | Precio | Velocidad | Asientos |
|---|---|---|---|
| Camioneta "Chacra" | $900K | Medio | 5 |
| Jeep "Sierra" | $5M | Medio | 4 |
| Buggy de playa | $18M | Rápido | 2 |
| Monster truck | $600M | Medio | 4 |
| Oruga de montaña | $1.5B | Lento | 4 |
| Quitanieve | $60M | Lento | 2 |


### Trabajo


| Vehículo | Precio | Velocidad | Asientos |
|---|---|---|---|
| Carrito de reparto | $5K | Lento | 1 |
| Moto de delivery | $40K | Medio | 1 |
| Furgón | $400K | Medio | 2 |
| Food truck | $2M | Lento | 3 |
| Taxi | $1M | Medio | 4 |
| Grúa remolque | $8M | Lento | 2 |
| Camión frigorífico | $30M | Lento | 2 |
| Camión con acoplado | $150M | Lento | 2 |
| Colectivo de dos pisos | $300M | Lento | 20 |
| Autobomba de desfile | $500M | Medio | 6 |
| Barredora | $4M | Lento | 1 |


### Agua


| Vehículo | Precio | Velocidad | Asientos |
|---|---|---|---|
| Bote a remo | $20K | Lento | 2 |
| Gomón | $600K | Medio | 4 |
| Moto de agua | $10M | Rápido | 2 |
| Lancha | $100M | Rápido | 6 |
| Velero | $400M | Medio | 8 |
| Yate | $8B | Medio | 16 |
| Submarino turístico | $40B | Lento | 8 |


### Aire


| Vehículo | Precio | Velocidad | Asientos |
|---|---|---|---|
| Globo aerostático | $200M | Lento | 4 |
| Ultraliviano | $700M | Medio | 1 |
| Helicóptero | $5B | Rápido | 4 |
| Avioneta | $12B | Rápido | 4 |
| Jet privado | $150B | Muy rápido | 8 |
| Dirigible publicitario | $300B | Lento | 10 |


### Especiales


| Vehículo | Precio | Velocidad | Asientos |
|---|---|---|---|
| Carro de caballos | $2M | Lento | 4 |
| Auto banana | $50M | Medio | 2 |
| Sillón motorizado | $75M | Lento | 1 |
| Hamburguesa móvil | $250M | Medio | 4 |
| Deslizador flotante | $20B | Rápido | 2 |
| Auto volador | $200B | Muy rápido | 4 |
| Moto lunar | $600B | Rápido | 2 |
| Cohete personal | $2T | Muy rápido | 1 |


## Manejo y garaje

- Arcade, no simulador: acelerar, frenar, girar, turbo y bocina. Botones grandes en celular; teclado y control en PC y consola.
- Sin daño ni choques violentos: el auto rebota y se abolla de forma caricaturesca; se repara en el taller.
- Garaje físico donde se ven tus autos; un solo vehículo activo por jugador.
- Llevar pasajeros: amigos en los asientos.
- Combustible opcional que nunca te deja tirado: da un bono de velocidad si cargaste (en tu propia estación es gratis).

## Tuning


| Parte | Opciones |
|---|---|
| Pintura | Lisa, metalizada, mate, dos colores, brillo neón |
| Vinilos | Tu logo, rayas, llamas, animales |
| Ruedas | 15 llantas, cubiertas de color, humo de derrape de color |
| Carrocería | Paragolpes, alerón, capot, faldones |
| Luces y sonido | Luces bajo el piso, bocinas con melodías propias, escape |
| Accesorios | Baúl de techo, mascota de copiloto, banderines |
| Rendimiento | Motor, turbo, frenos, neumáticos (5 niveles, con dinero del juego) |


## Qué se hace con los autos

- Repartos de tus propios negocios: pizza caliente antes de que se enfríe.
- Taxi: levantar pasajeros y cobrar propina por manejo suave.
- Transporte de insumos del campo a la fábrica (más rápido que esperar a Logística).
- Carreras: circuito, contrarreloj, rally en la sierra, drag, lanchas, carrera aérea por aros.
- Derrape y saltos con puntaje en zonas marcadas.
- Exhibición de autos semanal: el público vota.
- Auto antiguo para restaurar, pieza por pieza, buscada por toda la ciudad.
- Caravana de amigos con bono.
- Persecución: ayudar a la policía a frenar el camión de la Banda del Antifaz con redes.

## Notas técnicas

- Un chasis único y configurable (suspensión por raycast o por constraints) para todos los terrestres; no un script por auto.
- El conductor tiene la propiedad de red para que responda al instante; el servidor verifica velocidad y posición para detectar trampas.
- Vehículos abandonados se guardan solos a los 2 minutos.
- Los autos de jugadores no empujan ni atraviesan negocios (grupos de colisión).
- Tránsito NPC: pocos, por rutas fijas, animados en el cliente y sin física.
- Configuración por vehículo: id, modelo, precio, velocidad, aceleración, giro, asientos, categoría, rango requerido.

# 11. Vida en la ciudad: trabajos, actividades y secretos

Para cuando el jugador no quiere administrar. Todo paga algo, pero nunca más que manejar bien el imperio.

## 30 trabajos y changas


| Trabajo | Cómo se juega |
|---|---|
| Repartidor de pizza | Ruta contrarreloj |
| Taxista | Pasajeros con destino y propina |
| Colectivero | Respetar paradas y horarios |
| Camionero | Estacionar marcha atrás con acoplado |
| Cartero | Buzones correctos |
| Basurero | Recolectar y separar para reciclar |
| Bombero | Apagar incendios sin víctimas |
| Rescatista | Bajar gatos de árboles |
| Guardavidas | Vigilar la playa |
| Paseador de perros | Que no se enreden |
| Fotógrafo | Encontrar la toma pedida |
| Periodista | Cubrir eventos antes que otros |
| Pescador | Especies por horario y clima |
| Minero | Vetas raras |
| Jardinero | Podar figuras |
| Pintor de fachadas | Colorear por sectores prefijados |
| Electricista | Puzzles de cables |
| Plomero | Conectar caños |
| Mecánico | Diagnosticar ruidos |
| Gomero | Cambiar ruedas como en boxes |
| Valet | Estacionar sin rayar |
| Guía turístico | Llevar el grupo por los íconos |
| Piloto | Aterrizar suave |
| Capitán de ferry | Atracar sin golpear |
| Obrero | Encastrar vigas con grúa |
| DJ | Ritmo en la plaza |
| Malabarista | Reflejos en la peatonal |
| Detective | Resolver quién vació la vidriera |
| Inspector | Encontrar fallas en locales NPC |
| Cazarrecompensas | Atrapar a la Banda con red |


## Actividades libres

- Fútbol en el potrero, básquet, vóley playero, bolos, mini golf, karting, arcade, laser tag.
- Skate y parkour por azoteas.
- Pesca, camping con fogata, observatorio de noche.
- Montaña rusa en tu parque, tirolesa en la sierra, paracaídas desde la torre (aterrizaje siempre seguro).
- Bailes y gestos en la plaza, conciertos de evento.

## Coleccionables y secretos


| Colección | Cantidad | Premio |
|---|---|---|
| Monedas doradas en azoteas | 100 | Estela exclusiva |
| Fotos de lugares secretos | 30 | Cámara de oro |
| Piezas del auto clásico | 25 | Auto "Abuelo" restaurado |
| Fósiles | 20 | Sala nueva en el Museo |
| Peces | 40 | Acuario completo |
| Cartas del primer magnate | 15 | Historia y base secreta |
| Graffitis ya pintados | 20 | Mural en tu local |
| Gatos perdidos | 12 | Mascota exclusiva |


## Historia principal (opcional, en 8 capítulos)

El Fundador de Puerto Imperio dejó la ciudad a quien demuestre que puede levantarla. Un rival, Don Acapara (inventado), quiere comprar todo y poner el mismo local gris en cada esquina. Cada distrito es un capítulo: ganás el barrio con calidad y vecinos contentos, no a los golpes. Final: la inauguración del puerto y el título de Alcalde de Honor.

### Personajes

- Doña Rosa: tu primera clienta y tutora.
- Tito: mecánico que desbloquea tuning.
- Inspectora Vega: misiones de calidad.
- Profe Luz: investigación y robots.
- Capitán Marea: puerto y barcos.
- El Gran Antifaz: ladrón torpe que termina pidiendo trabajo.
- Don Acapara: el rival.

## Vivienda en la ciudad

Monoambiente en Barrio Viejo → casa con jardín → departamento en el Centro → mansión en la Sierra → penthouse en el Financiero → casa flotante → isla. Son espacios abiertos para decorar y mostrar, sin dormitorios ni baños transitables.

# 12. Casa, mascotas y cosméticos


| Categoría | Ejemplos | Utilidad |
|---|---|---|
| Casa del dueño | Departamento, casa, mansión, penthouse, base secreta (espacios abiertos) | Mostrar trofeos |
| Mascotas | Perro, gato, loro, pingüino, carpincho, dron mascota, dragoncito | Bono chico; se ganan o se compran directo |
| Avatar | Trajes de empresario, uniformes, sombreros, estelas | Estética |
| Local | Carteles, pisos, fachadas, música | Identidad |
| Logos | Constructor de logos con formas, íconos y colores | Aparece en ropa, camiones y cajas |


# 13. Social y multijugador

- Visitar parcelas y dejar una calificación con estrellas (1 por jugador por día).
- Ayudar: un amigo puede trabajar en tu local; ambos ganan.
- Alianzas de hasta 6 con proyecto común (puente, estadio, cohete).
- Franquicias: poner una sucursal de tu marca en la parcela de un amigo que acepta; regalías chicas y con tope.
- Rankings semanales: ingresos, reputación, decoración, ladrones atrapados. Semanales para que el nuevo pueda competir.
- Feria mensual: votar la mejor parcela.
- Intercambio de coleccionables: NO en v1 (fraudes, reglas de comercio de ítems pagos).
- Servidores privados como opción de pago.
- Referidos e invitaciones usando las funciones oficiales de Roblox.

# 14. Eventos, misiones y contenido agregable


## Misiones


| Tipo | Ejemplos | Premio |
|---|---|---|
| Historia | "El alcalde quiere una heladería" | Desbloqueos |
| Diarias (3) | Servir 30 clientes; atrapar 2 ladrones; mejorar 5 veces | $ + cofre gratis |
| Semanales (3) | Completar 5 contratos; ganar en la Arena | Fichas y cosmético |
| Logros | Primer millón, 10 negocios, cadena completa | Badges de Roblox |
| Racha | Volver días seguidos, con un día de gracia | Decoración exclusiva |


## Calendario anual


| Mes | Evento | Contenido |
|---|---|---|
| Enero | Verano en la playa | Resort, helados especiales |
| Febrero | Carnaval | Desfile y disfraces |
| Marzo | Vuelta al cole | Librería y mochilas |
| Abril | Pascua | Búsqueda de huevos |
| Mayo | Feria de ciencias | Inventos y robots |
| Junio | Mundial de barrio | Torneo en el Estadio |
| Julio | Vacaciones de invierno | Nieve y chocolate |
| Agosto | Día de las infancias | Juguetería |
| Septiembre | Primavera | Flores e invernadero |
| Octubre | Noche de sustos | Decoración y jefe fantasma |
| Noviembre | Gran Liquidación | Demanda récord |
| Diciembre | Fiestas | Fábrica de juguetes, regalos |


## Eventos de ciudad (cada 15–25 minutos)

Llega un crucero · Festival de comida · Hora pico · Apagón · Visita de famoso NPC · Lluvia de meteoritos decorativos · Invasión de gaviotas · Maratón · Feria del juguete · Inspector sorpresa · Descuento mayorista · Fiebre del oro en la mina.

## Cómo agregar cosas sin romper nada

Todo el contenido vive en tablas de configuración. Agregar un negocio, arma o evento es agregar una entrada y sus modelos, no programar de nuevo.

```
-- src/shared/Config/Businesses/Heladeria.luau
return {
    id = "ice_cream",            -- NUNCA cambiar: se usa en el guardado
    district = 1, order = 5, size = "small",
    nameKey = "biz.ice_cream",   -- texto traducible
    cost = 0, baseIncome = 0,    -- completar con el Balance
    maxLevel = 50,
    inputs = { milk = 2 }, outputs = { ice_cream = 1 },
    minigame = "StackScoops",    -- módulo en client/Minigames
    synergyWith = { "dairy" },
    model = "Buildings/IceCream",
}
```


# 15. Monetización

Precios en Robux: son hipótesis iniciales para probar, no datos de mercado.

## Pases (compra única)


| Pase | Robux | Beneficio |
|---|---|---|
| Doble ingreso | 399 | x2 permanente |
| Cobro automático | 149 | Junta la plata solo |
| VIP | 249 | Cartel, color de chat, zona decorativa |
| Lotes extra | 199 | +2 lotes visibles |
| Gerente offline | 199 | 50% y 12 h |
| Garage premium | 149 | Vehículos exclusivos (estéticos) |
| Pack constructor | 99 | Temas de decoración |
| Radio del local | 79 | Elegir entre música licenciada del catálogo |


## Productos repetibles (developer products)


| Producto | Robux | Beneficio |
|---|---|---|
| Bolsa de plata | 25 / 99 / 399 | Equivale a 15 min / 1,5 h / 8 h de TU ingreso |
| Turbo 2x por 30 min | 49 | No acumulable con sí mismo |
| Terminar construcción | 25 | Salta la espera |
| Piel de blaster | 49–149 | Sólo estética, compra directa |
| Revivir racha | 35 | Recupera la racha diaria |


## Reglas

- Todo lo que afecta la jugabilidad también se puede conseguir jugando, más lento.
- Sin cajas aleatorias pagas en v1. Si alguna vez las agregás: mostrar cada resultado con su porcentaje (suman 100%) y consultar PolicyService.
- Sin ventaja de combate con Robux.
- Sin cuentas regresivas falsas ni ventanas que interrumpan.
- La compra se confirma en ProcessReceipt sólo después de guardar.
- Ingreso alternativo: Creator Rewards (paga por participación) y servidores privados.

## Cuánta plata es

El cambio estándar de DevEx es US$0,0038 por Robux ganado: 30.000 Robux ganados = US$114. Tiene requisitos de elegibilidad. No cuentes con ingresos hasta tener retención probada: la mayoría de los juegos no llega a ese piso.

# 16. Interfaz, arte, sonido y arquitectura


## Interfaz (móvil primero)

- HUD: plata e ingreso/s arriba; barra "próximo objetivo"; 4 botones (Imperio, Tienda, Misiones, Mochila).
- Botones de al menos 44 px, textos grandes, íconos con color y forma.
- Nada tapa el joystick ni el botón de salto.
- Mapa del Imperio: lista y diagrama de cadenas, mejorar en lote (x1, x10, máx).
- Español e inglés desde el día 1 con claves de traducción.
- Accesibilidad: sin depender sólo del color, opción de reducir efectos.

## Arte y sonido

- Low-poly colorido y redondeado; paleta por distrito.
- Kit modular (paredes, techos, vidrieras) para armar negocios sin modelar cada uno de cero.
- Cada compra: animación de construcción, partículas y sonido.
- Sonidos del catálogo oficial o propios. Nada de música con derechos.
- Revisar cualquier modelo gratuito: suelen traer scripts maliciosos.

## Estructura del proyecto


```
src/
  server/   Services/ DataService, PlotService, BusinessService, EconomyService,
            SupplyService, NpcService, CombatService, RaidService, ShopService, VehicleService,
            CityService, JobService,
            QuestService, EventService, MonetizationService, AnalyticsService
  client/   Controllers/ UIController, InputController, MinigameController,
            NpcRenderController, CombatController, VehicleController, SoundController
  shared/   Config/ (Businesses, Vehicles, Districts, Jobs, Weapons, Quests, Events, Products, Balance)
            Types.luau, Net.luau, Format.luau
default.project.json   (Rojo)
```


## Datos del jugador


```
{
  version = 1,
  cash = 0, reputation = 0, legacyPoints = 0, rebirths = 0,
  businesses = { lemonade = { level = 0, slot = 1, staff = {} } },
  inventory = { weapons = {"broom"}, skins = {}, vehicles = {}, pets = {} },
  quests = { daily = {}, weekly = {}, resetAt = 0 },
  settings = {}, lastSeen = 0, purchaseIds = {}
}
```


## Reglas técnicas que no se negocian

- Servidor autoritativo: el cliente pide, el servidor decide. El cliente nunca manda cantidades de dinero.
- Validar en cada RemoteEvent: tipo, rango, propiedad, distancia y límite de frecuencia.
- Guardado con bloqueo de sesión (ProfileStore o equivalente) para evitar duplicaciones.
- Autoguardado, guardado al salir y en BindToClose. Migraciones por "version".
- Ingresos calculados en un solo bucle del servidor (1 vez por segundo), no un script por edificio.
- NPC dibujados en el cliente, sin Humanoid cuando sea posible; reutilizarlos.
- StreamingEnabled activado; modelos anclados y con pocas partes.
- Meta: 30 fps estables en un celular de gama baja.
- ProcessReceipt idempotente: guardar PurchaseId y devolver PurchaseGranted sólo tras persistir.
- Textos escritos por jugadores: siempre filtrados.

# 18. Plan, métricas y checklist


## Estimación de esfuerzo

Estimaciones mías, con alta incertidumbre, para una persona con ayuda de IA dedicando unas 15 horas por semana. El cuello de botella real son los modelos 3D y las pruebas, no el código.

| Hito | Fases | Semanas aprox. |
|---|---|---|
| Prototipo jugable | 0–1 | 2–3 |
| Versión de lanzamiento (con ciudad y vehículos) | 1B–7 | 18–30 |
| Cada distrito nuevo | 8+ | 2–4 |


## Métricas (metas orientativas, no estándares oficiales)


| Métrica | Meta inicial | Si falla |
|---|---|---|
| Completa el tutorial | > 80% | Acortar los primeros 2 minutos |
| Vuelve al día siguiente (D1) | > 12% | Metas más claras y ganancias offline |
| Vuelve a los 7 días | > 3% | Eventos y distritos |
| Duración media de sesión | > 10 min | Más decisiones, menos espera |
| Errores por sesión | Casi 0 | Congelar contenido y arreglar |


## Checklist antes de publicar

☐ Probado en celular real, PC y con 8 jugadores
☐ Guardado probado con cortes de conexión y salida brusca
☐ Compras de prueba entregadas una sola vez
☐ Remotos auditados
☐ Nombres de locales filtrados
☐ Cuestionario de contenido completado con honestidad
☐ Sin modelos de terceros con scripts sin revisar
☐ Sin marcas, personajes ni música ajenos
☐ Verificación en 2 pasos y chequeo de edad de la cuenta
☐ Reglas de Roblox releídas (cambian seguido)

# 19. Banco de ideas para más adelante


## Jugabilidad

- Gerente con personalidad que da consejos
- Modo desafío: 20 minutos con un solo negocio
- Recetas secretas por combinación
- Colección de clientes raros
- Álbum de productos
- Negocio ambulante en la zona salvaje
- Subasta de locales NPC con plata del juego
- Quiebra y rescate de un rival
- Modo foto
- Tour guiado por tu imperio

## Ciudad

- Alcalde con obras votadas
- Impuestos que financian fuegos artificiales
- Barrios que mejoran con tu inversión
- Noticiero con logros de jugadores
- Tráfico según tus negocios
- Transporte público propio
- Clima extremo raro
- Plaza que evoluciona con el servidor

## Colección

- Fósiles para el Museo
- Peces dorados
- Gemas únicas
- Autos clásicos
- Figuras de empleados
- Planos de edificios ocultos
- Sellos de cada distrito
- Mascotas por logros

## Cooperativo

- Cohete del servidor
- Rescate del crucero
- Torneo de cocina
- Cadena compartida entre dos amigos
- Incendio que apagan entre todos
- Jefe gigante de slime
- Feria con puestos de cada jugador

## Largo plazo

- Segunda ciudad en la nieve
- Ciudad submarina
- Colonia lunar
- Época medieval
- Modo temporada con ranking
- Constructor de parques avanzado
- Marca propia con línea de ropa en el juego
- Museo personal de tus renacimientos

## Ciudad y autos

- Día sin autos con bicicletas gratis
- Autocine en el estacionamiento
- Estacionamiento propio como negocio
- Autoescuela con licencia del juego para desbloquear camiones y aviones
- Peaje propio en tu puente
- Publicidad de tu marca en colectivos
- Rally anual que cruza todos los barrios
- Museo de autos clásicos
- Lavadero que recibe autos de otros jugadores
- Taller propio que tunea autos de amigos
- Carrito chocador en la feria
- Carrera de changuitos de supermercado
- Tren de carga para la cadena de suministro
- Semáforo inteligente comprado al municipio

## Vida urbana

- Teléfono del juego con mapa, mensajes de misiones y cámara
- Diario matutino de la ciudad
- Feria de los domingos
- Vecinos que te recuerdan y saludan
- Cumpleaños del negocio con torta
- Desfile con carrozas de tu marca
- Concurso de vidrieras
- Apagón nocturno con luciérnagas
- Cápsula del tiempo del servidor
- Estrella en la vereda para leyendas
- Globo publicitario
- Adoptar animales del refugio
- Huerta comunitaria
- Radio de la ciudad con noticias de tus logros

## Imperio

- Sucursales temáticas por barrio
- Marca propia en cajas y uniformes
- Sala de oficina con maqueta 3D de tu imperio
- Asamblea de socios para alianzas
- Gerentes con especialidad
- Patentes que mejoran toda la cadena
- Seguro contra imprevistos
- Exportación por barco a países inventados
- Premio anual del comercio
- Árbol genealógico de renacimientos

## Próximo paso concreto

Abrí Roblox Studio, instalá Rojo, pegá el PROMPT MAESTRO y después la Fase 0. No agregues nada de este documento hasta que los 3 primeros negocios sean divertidos.

---

# ESPECIFICACIÓN DETALLADA POR SISTEMA

Convenciones: Services viven en ServerScriptService, Controllers en StarterPlayerScripts, Config en ReplicatedStorage. Cada Service expone `Init()` (sin yields, registra dependencias) y `Start()` (conecta eventos). Todos los remotos se declaran en `Net.luau` con validador de tipos y límite de frecuencia. Un remoto rechazado no hace nada y suma a un contador por jugador (para detectar trampas).

## S01. DataService
- Responsabilidad: cargar, guardar, migrar y liberar perfiles con bloqueo de sesión.
- API: `GetProfile(player)`, `WaitForProfile(player, timeout)`, `Update(player, fn)`, `Release(player)`.
- Casos borde: el jugador se va mientras carga; DataStore caído (reintentos con espera creciente; si no carga, NO dejar jugar con datos vacíos: avisar y expulsar con mensaje amable); cierre del servidor (`BindToClose` con todos los perfiles en paralelo); perfil con versión más nueva que el código.
- Pruebas: entrar en dos servidores a la vez; apagar el servidor en medio de una compra; migrar un guardado v1 a v2.

## S02. EconomyService
- Responsabilidad: única fuente de verdad del dinero. Un solo bucle a 1 Hz calcula el ingreso de todos.
- API: `AddCash(player, amount, source)`, `TrySpend(player, amount, sink) -> boolean`, `GetIncomePerSecond(player)`.
- Reglas: nunca negativo; cada movimiento lleva `source`/`sink` para analítica; dinero en dos bolsas: `register` (caja sin depositar, robable por NPC) y `cash` (seguro). El banco deposita automático según mejora.
- Pruebas: gastar exactamente el saldo; dos compras simultáneas; números cercanos a 10^15.

## S03. BusinessService
- Responsabilidad: abrir, mejorar, ubicar en lotes y calcular ingreso de cada negocio.
- Remotos: `BuyBusiness(id)`, `UpgradeBusiness(id, qty: 1|10|"max")`, `PlaceBusiness(id, slot)`, `RemoveFromSlot(slot)`.
- Validaciones: id existe en Config; distrito desbloqueado; fondos; slot propio y del tamaño correcto; `qty` permitido.
- Fórmulas: las de la sección de Economía, en un módulo puro `Balance.luau` compartido, con pruebas unitarias.

## S04. BranchService (locales comprables)
- Responsabilidad: comprar y registrar los 600 locales del registro.
- Remotos: `BuyBranch(branchId)`, `DiscoverBranch(branchId)`.
- Validaciones: negocio asociado abierto; no comprado antes; distancia a la puerta (< 20 studs) o ya descubierto.
- Propiedad por jugador: el cartel con logo se dibuja en el cliente. El edificio del mapa es uno solo y compartido.
- Datos: guardar sólo la lista de ids comprados y descubiertos. El `id` de un local nunca cambia.
- Pruebas: dos jugadores compran el mismo local; re-entrar conserva los carteles.

## S05. PlotService
- Asigna 1 de 8 manzanas empresariales al entrar, construye desde los datos con presupuesto por cuadro (no todo en un frame), limpia al salir.
- Regreso rápido con `GoToMyBusiness`.

## S06. StaffService
- Contratar, asignar, subir nivel y cambiar uniforme. Empleados como datos; el NPC visible es decorativo y se dibuja en el cliente.
- Un empleado automatiza la acción del negocio a 80% de la calidad máxima: jugar a mano siempre rinde más.

## S07. SupplyService
- Grafo de insumos declarado en Config. Depósito con capacidad. Mayorista como respaldo automático.
- El cálculo es por tasas (unidades por segundo), no objeto por objeto.
- Validar al iniciar que el grafo no tenga ids rotos.

## S08. NpcService / NpcRenderController
- El servidor lleva contadores de clientes; el cliente dibuja peatones y clientes con un pool. Máximo 30 visibles en celular, 60 en PC.
- Los peatones esquivan vehículos; no reciben daño.

## S09. CombatService
- Remoto `FireWeapon(weaponId, origin, direction, clientTime)`.
- Servidor valida: arma poseída y equipada, cadencia, munición, distancia entre origin y el personaje, dirección normalizada, línea de visión.
- Daño sólo a NPC hostiles, salvo dentro de la Arena (jugadores que entraron voluntariamente). "Daño" = cansancio; al llegar a 0, sentado 3 s.
- El cliente muestra el disparo de inmediato; el servidor confirma el impacto.

## S10. RaidService
- Programa ataques de la Banda del Antifaz: intervalo 6-12 min, aviso 15 s, nunca en los primeros 8 min ni ausente.
- Tope de pérdida: 5% de 5 minutos de ingreso, sólo de la caja.
- Estados: Avisando, Entrando, Robando, Huyendo, Atrapado, Escapado. Máximo 1 ataque activo por jugador.

## S11. VehicleService / VehicleController
- `SpawnVehicle(id)`, `DespawnVehicle()`, `SetCustomization(id, part, value)`.
- Validaciones: poseído, punto de aparición libre sobre calle (o agua / pista según tipo), espera de 5 s entre apariciones.
- El conductor recibe propiedad de red; el servidor muestrea posición cada 0,5 s y corrige si supera la velocidad máxima con margen del 25%.

## S12. CityService
- Barrios, prosperidad compartida, ciclo día/noche, clima, tránsito (rutas por nodos), subte, colectivos, ferry.
- Reloj y clima los decide el servidor; las luces y la lluvia las dibuja el cliente.

## S13. JobService
- Los 30 trabajos usan 5 plantillas: Ruta (repartos, taxi), Puzzle (cables, caños), Timing (cocina, DJ), Búsqueda (detective, fotos), Estacionar.
- El servidor elige destinos y valida llegada y tiempo mínimo posible. Pago = 20-60 s de tu ingreso actual, con tope diario decreciente.

## S14. QuestService, AchievementService
- Diarias y semanales generadas con semilla por fecha UTC. Reclamar una sola vez. Badges con `BadgeService` dentro de pcall.

## S15. EventService
- Calendario en Config con fechas UTC; se activan y apagan solos. Eventos de ciudad cada 15-25 min, uno a la vez.

## S16. SocialService
- Visitas, calificaciones (1 por jugador por día), ayuda de amigos, alianzas, rankings semanales con OrderedDataStore.
- Todo texto de jugador pasa por `TextService:FilterStringAsync` y se muestra filtrado por receptor.

## S17. MonetizationService
- Pases con `MarketplaceService`, productos con `ProcessReceipt` idempotente, `PolicyService` al entrar. Sin azar pago.

## S18. AnalyticsService
- Embudo de inicio (10 pasos), fuentes y gastos de dinero, compras, abandono por minuto, errores. Sin datos personales.

# PANTALLAS (todas usables con un dedo)
1. HUD: dinero, ingreso/s, próximo objetivo, 4 botones.
2. Mapa del Imperio: negocios, lotes, sucursales, filtro "puedo comprar".
3. Ficha de negocio: nivel, ingreso, mejorar x1/x10/máx, empleados, sinergias.
4. Cadena de suministro: diagrama de nodos.
5. Mapa de la ciudad: 14 barrios, locales descubiertos, subte, misiones.
6. Ficha de local: precio, qué potencia, comprar.
7. Personal: contratar y asignar.
8. Armería: comprar, probar, mejorar.
9. Mochila: armas y gadgets con ruleta de selección.
10. Concesionaria y garaje.
11. Tuning.
12. Misiones (historia, diarias, semanales).
13. Teléfono: mensajes, cámara, radio, noticias.
14. Banco: depositar, préstamos, acciones ficticias.
15. Constructor de logo y nombre (filtrado).
16. Decoración por grilla.
17. Rankings y perfil.
18. Tienda de Robux (nunca se abre sola).
19. Renacimiento y árbol de Legado.
20. Ajustes: sonido, calidad, idioma, efectos reducidos.

# CONSTRUCCIÓN DE LA CIUDAD ENORME
- Tamaño final 8.000 x 8.000 studs, 14 barrios, 750 lugares del registro. Lanzamiento: 2 barrios.
- Plano por datos: cada barrio es un módulo con grilla de manzanas, calles, nodos de tránsito, y una lista de parcelas con id de lugar.
- Un generador (plugin o script de Studio) coloca fachadas modulares leyendo el registro: así se agregan locales sin modelar a mano.
- Kit: 40 fachadas, 15 techos, 20 carteles, 30 objetos de calle. Reutilizar MeshId y texturas.
- StreamingEnabled, `ModelStreamingMode` adecuado, LOD, sombras apagadas en objetos chicos.
- Cada lugar tiene: id, nombre, barrio, puerta, tipo, comprable, precio, negocio que potencia, fachada.
- Presupuesto a medir en un celular real por barrio: memoria, fps y tiempo de carga. Si no pasa, no se abre el barrio siguiente.

# DEFINICIÓN DE "TERMINADO" PARA CUALQUIER TAREA
1. Código completo, sin partes pendientes, en --!strict y sin avisos.
2. Probado en Studio con 2 o más jugadores simulados.
3. Sin errores en la consola.
4. Funciona con controles táctiles.
5. Validado contra un cliente tramposo.
6. Explicación de cómo probarlo y qué puede fallar.

---

# REGISTRO COMPLETO DE LA CIUDAD (750 lugares)

Locales comprables: id | nombre | barrio | negocio que potencia (+4%) | precio. La propiedad es por jugador. Precio ya calculado con redondear2(0.04*ingreso_base*600*1.15^k).


## Bancos y finanzas

- L01-01 | Banco del Puerto | El Puerto | Banco del imperio | $7.9B
- L01-02 | Banco Imperio Central | Centro | Banco del imperio | $9.1B
- L01-03 | Caja del Barrio Viejo | Barrio Viejo | Banco del imperio | $10B
- L01-04 | Banco La Bóveda | La Peatonal | Banco del imperio | $12B
- L01-05 | Banco Faro | El Puerto | Banco del imperio | $14B
- L01-06 | Crédito Vecinal | El Puerto | Banco del imperio | $16B
- L01-07 | Banco Andén | Distrito Financiero | Banco del imperio | $18B
- L01-08 | Mutual El Ombú | Centro | Banco del imperio | $21B
- L01-09 | Banco Cumbre | Barrio Viejo | Banco del imperio | $24B
- L01-10 | Financiera Brújula | La Peatonal | Banco del imperio | $28B
- L01-11 | Banco Marea | Polo Industrial | Banco del imperio | $32B
- L01-12 | Cofre de la Sierra | Bosque y Sierra | Banco del imperio | $37B
- L01-13 | Banco Obelisco | Centro | Banco del imperio | $42B
- L01-14 | Caja Rural del Sur | Campo Sur | Banco del imperio | $49B
- L01-15 | Banco Siderúrgico | Barrio Viejo | Banco del imperio | $56B
- L01-16 | Banco Aeronáutico | La Peatonal | Banco del imperio | $64B
- L01-17 | Casa de Cambio Gaviota | Polo Industrial | Banco del imperio | $74B
- L01-18 | Banco Dorado | El Puerto | Banco del imperio | $85B
- L01-19 | Ahorros Doña Rosa | Distrito Financiero | Banco del imperio | $98B
- L01-20 | Banco Torre Norte | Centro | Banco del imperio | $110B
- L01-21 | Banco Costanera | Costanera | Banco del imperio | $130B
- L01-22 | Fondo Emprendedor | La Peatonal | Banco del imperio | $150B
- L01-23 | Banco Estación | Polo Industrial | Banco del imperio | $170B
- L01-24 | Seguros Paraguas | El Puerto | Banco del imperio | $200B
- L01-25 | Banco Cometa | Distrito Financiero | Banco del imperio | $230B
- L01-26 | Banco del Reloj | Centro | Banco del imperio | $260B
- L01-27 | Cooperativa La Colmena | Barrio Viejo | Banco del imperio | $300B
- L01-28 | Banco Vidriera | La Peatonal | Banco del imperio | $340B
- L01-29 | Banco Lanzadera | Islas y Base Espacial | Banco del imperio | $400B
- L01-30 | Reserva de Puerto Imperio | El Puerto | Banco del imperio | $460B

## Fábricas y plantas

- L02-01 | Textil La Hilandera | Polo Industrial | Fábrica textil | $1.2M
- L02-02 | Telares del Sur | El Puerto | Fábrica de alimentos | $1.8M
- L02-03 | Fábrica de Galletitas Crocante | Campo Sur | Fábrica de muebles | $2.6M
- L02-04 | Conservas Don Tito | Bosque y Sierra | Fábrica de juguetes | $3.6M
- L02-05 | Gaseosas Burbuja | Polo Industrial | Fundición | $5M
- L02-06 | Muebles Nogal | El Puerto | Fábrica de electrónica | $7.2M
- L02-07 | Carpintería Industrial Roble | Polo Industrial | Fábrica de autos | $10M
- L02-08 | Juguetes Trompo | Bosque y Sierra | Fábrica de robots | $15M
- L02-09 | Plásticos Arcoíris | Polo Industrial | Fábrica textil | $1.4M
- L02-10 | Acería El Yunque | El Puerto | Fábrica de alimentos | $2M
- L02-11 | Fundición Brasa | Campo Sur | Fábrica de muebles | $3M
- L02-12 | Cables Relámpago | Bosque y Sierra | Fábrica de juguetes | $4.1M
- L02-13 | Electrónica Chispa | Polo Industrial | Fundición | $5.8M
- L02-14 | Chips Nanito | El Puerto | Fábrica de electrónica | $8.3M
- L02-15 | Pantallas Lumen | Campo Sur | Fábrica de autos | $12M
- L02-16 | Autos Gorrión | Bosque y Sierra | Fábrica de robots | $17M
- L02-17 | Motores Trueno | Polo Industrial | Fábrica textil | $1.7M
- L02-18 | Carrocerías Avenida | El Puerto | Fábrica de alimentos | $2.3M
- L02-19 | Robótica Tuerca | Campo Sur | Fábrica de muebles | $3.5M
- L02-20 | Autómatas Luz | Bosque y Sierra | Fábrica de juguetes | $4.8M
- L02-21 | Vidriería Cristal | Polo Industrial | Fundición | $6.7M
- L02-22 | Envases Caja Feliz | El Puerto | Fábrica de electrónica | $9.5M
- L02-23 | Papelera del Bosque | Bosque y Sierra | Fábrica de autos | $14M
- L02-24 | Pinturas Camaleón | Bosque y Sierra | Fábrica de robots | $19M
- L02-25 | Neumáticos Redondo | Polo Industrial | Fábrica textil | $1.9M
- L02-26 | Zapatos Pisada | El Puerto | Fábrica de alimentos | $2.7M
- L02-27 | Golosinas Caramelo | Campo Sur | Fábrica de muebles | $4M
- L02-28 | Astillero Ancla | Bosque y Sierra | Fábrica de juguetes | $5.5M
- L02-29 | Paneles Solares Girasol | Polo Industrial | Fundición | $7.7M
- L02-30 | Cohetes Despegue | El Puerto | Fábrica de electrónica | $11M

## Tiendas de ropa y calzado

- L03-01 | Moda Brisa | La Peatonal | Tienda de ropa | $550
- L03-02 | El Perchero | Centro | Zapatería | $790
- L03-03 | Zapatillas Salto | Barrio Viejo | Tienda de ropa | $630
- L03-04 | Botas del Gaucho | Playa Grande | Zapatería | $910
- L03-05 | Urbano 14 | La Peatonal | Tienda de ropa | $730
- L03-06 | La Remera Loca | Centro | Zapatería | $1K
- L03-07 | Sastrería Elegancia | Barrio Viejo | Tienda de ropa | $840
- L03-08 | Trajes de Baño Ola | Playa Grande | Zapatería | $1.2K
- L03-09 | Abrigos Nevado | Bosque y Sierra | Tienda de ropa | $970
- L03-10 | Gorras Cima | Centro | Zapatería | $1.4K
- L03-11 | Pisada Firme | Barrio Viejo | Tienda de ropa | $1.1K
- L03-12 | Talles Para Todos | Playa Grande | Zapatería | $1.6K
- L03-13 | Feria Americana Vintage | La Peatonal | Tienda de ropa | $1.3K
- L03-14 | Deportiva Gol | Centro | Zapatería | $1.8K
- L03-15 | Pequeños Estilos | Barrio Viejo | Tienda de ropa | $1.5K
- L03-16 | Medias Disparejas | Playa Grande | Zapatería | $2.1K
- L03-17 | Cuero y Punto | La Peatonal | Tienda de ropa | $1.7K
- L03-18 | Neón Wear | Centro | Zapatería | $2.4K
- L03-19 | Vestidos Amapola | Barrio Viejo | Tienda de ropa | $1.9K
- L03-20 | Camperas Ventisca | Playa Grande | Zapatería | $2.8K
- L03-21 | Ojotas Bahía | La Peatonal | Tienda de ropa | $2.2K
- L03-22 | Uniformes Oficio | Centro | Zapatería | $3.2K
- L03-23 | Disfraces Carnaval | Barrio Viejo | Tienda de ropa | $2.6K
- L03-24 | Moda Galaxia | Playa Grande | Zapatería | $3.7K
- L03-25 | Sombreros Don Ala | La Peatonal | Tienda de ropa | $3K
- L03-26 | Tacos y Suelas | Centro | Zapatería | $4.2K
- L03-27 | Skate Rueda | Barrio Viejo | Tienda de ropa | $3.4K
- L03-28 | Pilotos Lluvia | Playa Grande | Zapatería | $4.9K
- L03-29 | Boutique Faro | El Puerto | Tienda de ropa | $3.9K
- L03-30 | Outlet Central | Centro | Zapatería | $5.6K

## Restaurantes y comida

- L04-01 | Parrilla El Quincho | Paseo Gastronómico | Hamburguesería | $19K
- L04-02 | Pizzería La Güera | Costanera | Pizzería | $26K
- L04-03 | Burger Cohete | Centro | Parrilla | $38K
- L04-04 | Sushi Marea | Barrio Viejo | Sushi | $53K
- L04-05 | Empanadas La Abuela | Playa Grande | Flota de food trucks | $110K
- L04-06 | Taquería Picante | Ciudad Diversión | Hamburguesería | $22K
- L04-07 | Pastas Nonna | Paseo Gastronómico | Pizzería | $30K
- L04-08 | Milanesas El Rey | Costanera | Parrilla | $44K
- L04-09 | Panchos Veloz | Centro | Sushi | $61K
- L04-10 | Wok Dragón Verde | Barrio Viejo | Flota de food trucks | $120K
- L04-11 | Comedor de la Estación | Playa Grande | Hamburguesería | $25K
- L04-12 | Mariscos El Muelle | El Puerto | Pizzería | $35K
- L04-13 | Arepas Sol | Paseo Gastronómico | Parrilla | $51K
- L04-14 | Ramen Nube | Costanera | Sushi | $70K
- L04-15 | Choripán Campeón | Centro | Flota de food trucks | $140K
- L04-16 | Rotisería Domingo | Barrio Viejo | Hamburguesería | $28K
- L04-17 | Veggie Brote | Playa Grande | Pizzería | $40K
- L04-18 | Pollo Dorado | Ciudad Diversión | Parrilla | $58K
- L04-19 | Bodegón del Puerto | El Puerto | Sushi | $80K
- L04-20 | Crepas Torre | Costanera | Flota de food trucks | $160K
- L04-21 | Faláfel Oasis | Centro | Hamburguesería | $33K
- L04-22 | Sándwiches Triple | Barrio Viejo | Pizzería | $46K
- L04-23 | Fondue Nevado | Bosque y Sierra | Parrilla | $67K
- L04-24 | Tenedor Libre Gigante | Ciudad Diversión | Sushi | $92K
- L04-25 | Hamburguesas Doña Rosa | Paseo Gastronómico | Flota de food trucks | $190K
- L04-26 | Pizza Galáctica | Costanera | Hamburguesería | $38K
- L04-27 | Asado del Campo | Campo Sur | Pizzería | $53K
- L04-28 | Waffles Feria | Barrio Viejo | Parrilla | $77K
- L04-29 | Cocina Mirador | Playa Grande | Sushi | $110K
- L04-30 | Buffet Aeropuerto | Aeropuerto | Flota de food trucks | $220K

## Cafeterías, panaderías y dulces

- L05-01 | Panadería La Espiga | Barrio Viejo | Panadería | $96
- L05-02 | Facturas Don Pepe | Centro | Heladería | $190
- L05-03 | Horno de Barro | La Peatonal | Cafetería | $13K
- L05-04 | Medialunas del Centro | Centro | Chocolatería | $77K
- L05-05 | Café Obelisco | Centro | Panadería | $110
- L05-06 | Café Andén | Playa Grande | Heladería | $220
- L05-07 | Espuma y Taza | Barrio Viejo | Cafetería | $15K
- L05-08 | Helados Polo Norte | Centro | Chocolatería | $88K
- L05-09 | Heladería Tres Bochas | La Peatonal | Panadería | $130
- L05-10 | Cremoso | Paseo Gastronómico | Heladería | $260
- L05-11 | Granizados Bahía | Costanera | Cafetería | $17K
- L05-12 | Chocolatería Trufa | Playa Grande | Chocolatería | $100K
- L05-13 | Bombones Sierra | Bosque y Sierra | Panadería | $150
- L05-14 | Churros La Rueda | Centro | Heladería | $300
- L05-15 | Donas Órbita | La Peatonal | Cafetería | $20K
- L05-16 | Tortas Cumpleaños | Paseo Gastronómico | Chocolatería | $120K
- L05-17 | Alfajores Doble | Costanera | Panadería | $170
- L05-18 | Jugos Pulpa | Playa Grande | Heladería | $340
- L05-19 | Licuados Tropical | Barrio Viejo | Cafetería | $23K
- L05-20 | Café Biblioteca | Centro | Chocolatería | $130K
- L05-21 | Pastelería Merengue | La Peatonal | Panadería | $190
- L05-22 | Galletería Miga | Paseo Gastronómico | Heladería | $390
- L05-23 | Garrapiñada Plaza | Costanera | Cafetería | $27K
- L05-24 | Algodón de Azúcar Nube | Playa Grande | Chocolatería | $150K
- L05-25 | Pochoclos Estreno | Barrio Viejo | Panadería | $220
- L05-26 | Té del Jardín | Centro | Heladería | $450
- L05-27 | Waffle y Miel | La Peatonal | Cafetería | $31K
- L05-28 | Pan de Campo | Paseo Gastronómico | Chocolatería | $180K
- L05-29 | Caramelería Arcoíris | Costanera | Panadería | $260
- L05-30 | Café Torre Control | Aeropuerto | Heladería | $520

## Supermercados, almacenes y verdulerías

- L06-01 | Almacén Don Carlos | Barrio Viejo | Puesto de limonada | $48
- L06-02 | Kiosco 24 | Centro | Kiosco | $67
- L06-03 | Súper Estrella | Campo Sur | Verdulería | $140
- L06-04 | Mercado Central | Centro | Puesto de limonada | $55
- L06-05 | Verdulería La Huerta | Barrio Viejo | Kiosco | $77
- L06-06 | Autoservicio El Sol | Centro | Verdulería | $160
- L06-07 | Despensa Vecina | Campo Sur | Puesto de limonada | $63
- L06-08 | Mayorista Gigante | La Peatonal | Kiosco | $89
- L06-09 | Kiosco de la Escuela | Barrio Viejo | Verdulería | $180
- L06-10 | Frutería Sandía | Centro | Puesto de limonada | $73
- L06-11 | Mercadito Rural | Campo Sur | Kiosco | $100
- L06-12 | Hipermercado Imperio | La Peatonal | Verdulería | $210
- L06-13 | Granel y Bolsa | Barrio Viejo | Puesto de limonada | $84
- L06-14 | Súper Canasta | Centro | Kiosco | $120
- L06-15 | Kiosco Parada | Campo Sur | Verdulería | $240
- L06-16 | Carnicería La Tranquera | La Peatonal | Puesto de limonada | $97
- L06-17 | Fiambrería Queso | Barrio Viejo | Kiosco | $140
- L06-18 | Pescadería Escama | Centro | Verdulería | $280
- L06-19 | Minimarket Luna | Campo Sur | Puesto de limonada | $110
- L06-20 | Proveeduría Camping | La Peatonal | Kiosco | $160
- L06-21 | Almacén Marinero | Barrio Viejo | Verdulería | $320
- L06-22 | Kiosco Estadio | Centro | Puesto de limonada | $130
- L06-23 | Feria Franca | Campo Sur | Kiosco | $180
- L06-24 | Super Ahorro | La Peatonal | Verdulería | $360
- L06-25 | La Alacena | Barrio Viejo | Puesto de limonada | $150
- L06-26 | Mercado de Pulgas | Centro | Kiosco | $210
- L06-27 | Dietética Semilla | Campo Sur | Verdulería | $420
- L06-28 | Polirrubro Tito | La Peatonal | Puesto de limonada | $170
- L06-29 | Kiosco Terminal | Barrio Viejo | Kiosco | $240
- L06-30 | Bazar Todo Junto | Centro | Verdulería | $480

## Tecnología y videojuegos

- L07-01 | TecnoMundo | La Peatonal | Tienda de electrónica | $9.1K
- L07-02 | Pixel Store | Centro | Estudio de videojuegos | $12B
- L07-03 | Celulares Señal | Distrito Financiero | Canal de TV | $16B
- L07-04 | Consolas Nivel Uno | Ciudad Diversión | Tienda de electrónica | $10K
- L07-05 | Compu Byte | La Peatonal | Estudio de videojuegos | $13B
- L07-06 | Audio Parlante | Centro | Canal de TV | $18B
- L07-07 | Cámaras Foco | Distrito Financiero | Tienda de electrónica | $12K
- L07-08 | Reparaciones Soldador | Ciudad Diversión | Estudio de videojuegos | $15B
- L07-09 | Gamer Cueva | La Peatonal | Canal de TV | $21B
- L07-10 | Estudio Píxel Gordo | Centro | Tienda de electrónica | $14K
- L07-11 | Estudio Bit Feliz | Distrito Financiero | Estudio de videojuegos | $18B
- L07-12 | Arcade Devs | Ciudad Diversión | Canal de TV | $24B
- L07-13 | Canal Puerto TV | La Peatonal | Tienda de electrónica | $16K
- L07-14 | Señal Imperio | Centro | Estudio de videojuegos | $20B
- L07-15 | Radio Antena | Distrito Financiero | Canal de TV | $28B
- L07-16 | Productora Claqueta | Ciudad Diversión | Tienda de electrónica | $18K
- L07-17 | Drones Halcón | La Peatonal | Estudio de videojuegos | $23B
- L07-18 | Impresión 3D Capa | Centro | Canal de TV | $32B
- L07-19 | Smart Casa | Distrito Financiero | Tienda de electrónica | $21K
- L07-20 | Cables y Más | Ciudad Diversión | Estudio de videojuegos | $27B
- L07-21 | Realidad Virtual Portal | La Peatonal | Canal de TV | $37B
- L07-22 | Electro Rayo | Centro | Tienda de electrónica | $24K
- L07-23 | Relojes Digitales Tic | Distrito Financiero | Estudio de videojuegos | $31B
- L07-24 | Auriculares Bajo | Ciudad Diversión | Canal de TV | $43B
- L07-25 | Servidores Nube | La Peatonal | Tienda de electrónica | $28K
- L07-26 | Estudio Animado Garabato | Centro | Estudio de videojuegos | $35B
- L07-27 | Editorial Viñeta | Distrito Financiero | Canal de TV | $49B
- L07-28 | Televisores Plano | Ciudad Diversión | Tienda de electrónica | $32K
- L07-29 | Gadgets Inventor | La Peatonal | Estudio de videojuegos | $41B
- L07-30 | Torre Satelital | Centro | Canal de TV | $57B

## Hogar, muebles y joyerías

- L08-01 | Muebles del Hogar | La Peatonal | Mueblería | $4.6K
- L08-02 | Living Cómodo | Centro | Joyería | $6.5K
- L08-03 | Colchones Nube | Distrito Financiero | Constructora | $2.9B
- L08-04 | Iluminación Farol | El Puerto | Mueblería | $5.2K
- L08-05 | Bazar Cocina Feliz | La Peatonal | Joyería | $7.5K
- L08-06 | Alfombras Oriente Lejano | Centro | Constructora | $3.3B
- L08-07 | Decoración Maceta | Distrito Financiero | Mueblería | $6K
- L08-08 | Cortinas Brisa | Polo Industrial | Joyería | $8.6K
- L08-09 | Electro Hogar | La Peatonal | Constructora | $3.8B
- L08-10 | Ferretería El Tornillo | Centro | Mueblería | $6.9K
- L08-11 | Pinturería Color | Distrito Financiero | Joyería | $9.9K
- L08-12 | Vivero Verde | Polo Industrial | Constructora | $4.4B
- L08-13 | Joyería Zafiro | La Peatonal | Mueblería | $8K
- L08-14 | Relojería Péndulo | Centro | Joyería | $11K
- L08-15 | Gemas de la Mina | Distrito Financiero | Constructora | $5B
- L08-16 | Oro Fino | Polo Industrial | Mueblería | $9.2K
- L08-17 | Anillos Promesa | La Peatonal | Joyería | $13K
- L08-18 | Antigüedades Baúl | Centro | Constructora | $5.8B
- L08-19 | Espejos Reflejo | Distrito Financiero | Mueblería | $11K
- L08-20 | Constructora Ladrillo | Polo Industrial | Joyería | $15K
- L08-21 | Constructora Andamio | La Peatonal | Constructora | $6.7B
- L08-22 | Arenera Duna | Centro | Mueblería | $12K
- L08-23 | Aberturas Marco | Distrito Financiero | Joyería | $17K
- L08-24 | Sanitarios Gota | Polo Industrial | Constructora | $7.7B
- L08-25 | Maderas Tablón | La Peatonal | Mueblería | $14K
- L08-26 | Herrería Forja | Centro | Joyería | $20K
- L08-27 | Vidrios Transparente | Distrito Financiero | Constructora | $8.8B
- L08-28 | Cerámicas Mosaico | Polo Industrial | Mueblería | $16K
- L08-29 | Mudanzas Hormiga | La Peatonal | Joyería | $23K
- L08-30 | Arquitectura Plano | Centro | Constructora | $10B

## Juguetes, librerías y mascotas

- L09-01 | Juguetería El Barrilete | La Peatonal | Juguetería | $1.6K
- L09-02 | Mundo Peluche | Barrio Viejo | Librería | $2.3K
- L09-03 | Bloques y Más | Centro | Tienda de mascotas | $3.1K
- L09-04 | La Casa del Trompo | Ciudad Diversión | Veterinaria | $700M
- L09-05 | Robots Amigos | La Peatonal | Juguetería | $1.8K
- L09-06 | Muñecos Fantasía | Barrio Viejo | Librería | $2.6K
- L09-07 | Rompecabezas Pieza | Centro | Tienda de mascotas | $3.6K
- L09-08 | Librería El Faro | El Puerto | Veterinaria | $800M
- L09-09 | Papelería Lápiz | La Peatonal | Juguetería | $2.1K
- L09-10 | Comiquería Héroe Verde | Barrio Viejo | Librería | $3K
- L09-11 | Libros Usados Polilla | Centro | Tienda de mascotas | $4.1K
- L09-12 | Útiles Mochila | Ciudad Diversión | Veterinaria | $920M
- L09-13 | Arte y Témpera | La Peatonal | Juguetería | $2.4K
- L09-14 | Disquería Vinilo | Barrio Viejo | Librería | $3.5K
- L09-15 | Instrumentos Acorde | Centro | Tienda de mascotas | $4.7K
- L09-16 | Mascotas Huellitas | Ciudad Diversión | Veterinaria | $1.1B
- L09-17 | Acuarios Burbuja | La Peatonal | Juguetería | $2.8K
- L09-18 | Pajarería Trino | Barrio Viejo | Librería | $4K
- L09-19 | Veterinaria San Bigotes | Centro | Tienda de mascotas | $5.5K
- L09-20 | Peluquería Canina Espuma | Ciudad Diversión | Veterinaria | $1.2B
- L09-21 | Guardería Patas | La Peatonal | Juguetería | $3.2K
- L09-22 | Alimentos Hueso | Barrio Viejo | Librería | $4.6K
- L09-23 | Refugio Segunda Casa | Centro | Tienda de mascotas | $6.3K
- L09-24 | Juegos de Mesa Dado | Ciudad Diversión | Veterinaria | $1.4B
- L09-25 | Cotillón Globo | La Peatonal | Juguetería | $3.7K
- L09-26 | Barriletes Viento | Barrio Viejo | Librería | $5.3K
- L09-27 | Maquetas Escala | Centro | Tienda de mascotas | $7.2K
- L09-28 | Figuras Vitrina | Ciudad Diversión | Veterinaria | $1.6B
- L09-29 | Regalería Moño | La Peatonal | Juguetería | $4.3K
- L09-30 | Correo de Regalos | Barrio Viejo | Librería | $6.1K

## Hoteles y hospedajes

- L10-01 | Hotel Imperial del Puerto | El Puerto | Hostel | $21M
- L10-02 | Hostel La Mochila | Playa Grande | Hotel | $29M
- L10-03 | Hotel Obelisco | Centro | Resort de playa | $41M
- L10-04 | Resort Palmeras | Bosque y Sierra | Hostel | $24M
- L10-05 | Resort Coral | Aeropuerto | Hotel | $33M
- L10-06 | Cabañas El Pino | Distrito Financiero | Resort de playa | $47M
- L10-07 | Posada del Campo | Campo Sur | Hostel | $27M
- L10-08 | Hotel Estación | Playa Grande | Hotel | $38M
- L10-09 | Hotel Aeropuerto | Aeropuerto | Resort de playa | $54M
- L10-10 | Hostel Gaviota | Bosque y Sierra | Hostel | $31M
- L10-11 | Gran Hotel Faro | El Puerto | Hotel | $44M
- L10-12 | Hotel Boutique Reloj | Distrito Financiero | Resort de playa | $62M
- L10-13 | Refugio de Montaña | Bosque y Sierra | Hostel | $36M
- L10-14 | Hotel Costanera | Costanera | Hotel | $50M
- L10-15 | Resort Arena Blanca | Costanera | Resort de playa | $71M
- L10-16 | Apart Torre Sur | Bosque y Sierra | Hostel | $42M
- L10-17 | Hostería La Cascada | Bosque y Sierra | Hotel | $58M
- L10-18 | Glamping Estrellas | Distrito Financiero | Resort de playa | $82M
- L10-19 | Hotel Marina | Centro | Hostel | $48M
- L10-20 | Lodge del Bosque | Bosque y Sierra | Hotel | $67M
- L10-21 | Hotel Galaxia | Costanera | Resort de playa | $94M
- L10-22 | Hostel Viajero | Bosque y Sierra | Hostel | $55M
- L10-23 | Hotel Financiero Plaza | Distrito Financiero | Hotel | $77M
- L10-24 | Resort Isla Serena | Islas y Base Espacial | Resort de playa | $110M
- L10-25 | Posada Doña Rosa | Centro | Hostel | $63M
- L10-26 | Hotel Carnaval | Playa Grande | Hotel | $88M
- L10-27 | Motorhome Park Ruta | Costanera | Resort de playa | $120M
- L10-28 | Hotel Cristal | Bosque y Sierra | Hostel | $73M
- L10-29 | Termas del Cerro | Bosque y Sierra | Hotel | $100M
- L10-30 | Hotel Lanzadera | Islas y Base Espacial | Resort de playa | $140M

## Concesionarias, talleres y tuning

- L11-01 | Concesionaria Gorrión | Polo Industrial | Concesionaria | $2B
- L11-02 | Autos del Centro | Centro | Lavadero de autos | $290
- L11-03 | Motos Trueno | Campo Sur | Concesionaria | $2.3B
- L11-04 | Bicicletería La Cadena | Aeropuerto | Lavadero de autos | $330
- L11-05 | Taller de Tito | Polo Industrial | Concesionaria | $2.6B
- L11-06 | Tuning Neón | Centro | Lavadero de autos | $380
- L11-07 | Gomería El Parche | Campo Sur | Concesionaria | $3B
- L11-08 | Chapa y Pintura Brillo | Aeropuerto | Lavadero de autos | $440
- L11-09 | Lavadero Espuma | Polo Industrial | Concesionaria | $3.4B
- L11-10 | Lavadero Express | Centro | Lavadero de autos | $500
- L11-11 | Camiones Titán | Campo Sur | Concesionaria | $4B
- L11-12 | Náutica Marea | Aeropuerto | Lavadero de autos | $580
- L11-13 | Aviación Ala Delta | Aeropuerto | Concesionaria | $4.6B
- L11-14 | Cuatris Barro | Centro | Lavadero de autos | $670
- L11-15 | Autos Clásicos Bronce | Campo Sur | Concesionaria | $5.2B
- L11-16 | Deportivos Cometa | Aeropuerto | Lavadero de autos | $770
- L11-17 | Eléctricos Voltio | Polo Industrial | Concesionaria | $6B
- L11-18 | Repuestos Bujía | Centro | Lavadero de autos | $880
- L11-19 | Desarmadero Rueda | Campo Sur | Concesionaria | $6.9B
- L11-20 | Vinilos y Ploteos | Aeropuerto | Lavadero de autos | $1K
- L11-21 | Llantas Giro | Polo Industrial | Concesionaria | $8B
- L11-22 | Escapes Rugido | Centro | Lavadero de autos | $1.2K
- L11-23 | Taller Dos Hermanos | Campo Sur | Concesionaria | $9.2B
- L11-24 | Karting Shop | Aeropuerto | Lavadero de autos | $1.3K
- L11-25 | Jeeps Sierra | Bosque y Sierra | Concesionaria | $11B
- L11-26 | Furgones Carga | Centro | Lavadero de autos | $1.5K
- L11-27 | Yates Horizonte | Campo Sur | Concesionaria | $12B
- L11-28 | Helicópteros Hélice | Aeropuerto | Lavadero de autos | $1.8K
- L11-29 | Lavadero de Camiones | Polo Industrial | Concesionaria | $14B
- L11-30 | Concesionaria Espacial | Islas y Base Espacial | Lavadero de autos | $2K

## Estaciones de servicio y energía

- L12-01 | Estación Ruta 1 | Centro | Estación de servicio | $1.4B
- L12-02 | Nafta del Sur | Polo Industrial | Estación de servicio | $1.6B
- L12-03 | Surtidor Gaucho | Campo Sur | Estación de servicio | $1.8B
- L12-04 | EcoCarga Centro | Aeropuerto | Estación de servicio | $2.1B
- L12-05 | Estación Faro | El Puerto | Estación de servicio | $2.4B
- L12-06 | GNC La Llama | Bosque y Sierra | Estación de servicio | $2.8B
- L12-07 | Parador Camionero | Centro | Estación de servicio | $3.2B
- L12-08 | Estación Costanera | Costanera | Estación de servicio | $3.7B
- L12-09 | Combustibles Sierra | Bosque y Sierra | Estación de servicio | $4.3B
- L12-10 | Cargadores Voltio | Aeropuerto | Estación de servicio | $4.9B
- L12-11 | Estación Aeropuerto | Aeropuerto | Estación de servicio | $5.6B
- L12-12 | Marina Fuel | Bosque y Sierra | Estación de servicio | $6.5B
- L12-13 | Estación del Campo | Campo Sur | Estación de servicio | $7.4B
- L12-14 | Surtidor Obelisco | Centro | Estación de servicio | $8.6B
- L12-15 | Estación Polo | Campo Sur | Estación de servicio | $9.8B
- L12-16 | Parador El Mate | Aeropuerto | Estación de servicio | $11B
- L12-17 | EcoCarga Playa | Playa Grande | Estación de servicio | $13B
- L12-18 | Estación Puente | Bosque y Sierra | Estación de servicio | $15B
- L12-19 | Estación Túnel | Centro | Estación de servicio | $17B
- L12-20 | Biocombustible Maíz | Polo Industrial | Estación de servicio | $20B
- L12-21 | Parque Eólico Molino | Campo Sur | Estación de servicio | $23B
- L12-22 | Central Solar Brillo | Centro | Estación de servicio | $26B
- L12-23 | Represa Cascada | Bosque y Sierra | Estación de servicio | $30B
- L12-24 | Estación Autódromo | Bosque y Sierra | Estación de servicio | $35B
- L12-25 | Surtidor Feria | Centro | Estación de servicio | $40B
- L12-26 | Estación Nocturna | Polo Industrial | Estación de servicio | $46B
- L12-27 | Estación Autopista Norte | Campo Sur | Estación de servicio | $53B
- L12-28 | Estación Autopista Oeste | Aeropuerto | Estación de servicio | $61B
- L12-29 | Cargadores Torre | Costanera | Estación de servicio | $70B
- L12-30 | Estación Cosmos | Bosque y Sierra | Estación de servicio | $80B

## Gimnasios y clubes

- L13-01 | Gimnasio Pesa Pesada | Centro | Gimnasio | $480M
- L13-02 | Club Social Barrio Viejo | Barrio Viejo | Estadio | $340M
- L13-03 | Club Atlético Puerto | Playa Grande | Gimnasio | $550M
- L13-04 | Crossfit Yunque | Ciudad Diversión | Estadio | $390M
- L13-05 | Yoga Loto | Costanera | Gimnasio | $630M
- L13-06 | Club de Remo | Centro | Estadio | $440M
- L13-07 | Natatorio Delfín | Barrio Viejo | Gimnasio | $730M
- L13-08 | Cancha El Potrero | Playa Grande | Estadio | $510M
- L13-09 | Básquet La Bandeja | Ciudad Diversión | Gimnasio | $840M
- L13-10 | Tenis Polvo Rojo | Costanera | Estadio | $590M
- L13-11 | Escalada Pared | Centro | Gimnasio | $970M
- L13-12 | Skate Park Rampa | Barrio Viejo | Estadio | $680M
- L13-13 | Boxeo de Guantes Blandos | Playa Grande | Gimnasio | $1.1B
- L13-14 | Club Náutico | Ciudad Diversión | Estadio | $780M
- L13-15 | Pádel Doble Vidrio | Costanera | Gimnasio | $1.3B
- L13-16 | Bowling Pino | Centro | Estadio | $890M
- L13-17 | Patinaje Hielo Azul | Barrio Viejo | Gimnasio | $1.5B
- L13-18 | Dojo Grulla | Playa Grande | Estadio | $1B
- L13-19 | Academia de Baile Compás | Ciudad Diversión | Gimnasio | $1.7B
- L13-20 | Club Ciclista | Costanera | Estadio | $1.2B
- L13-21 | Surf School Ola | Centro | Gimnasio | $1.9B
- L13-22 | Golf Banderín | Barrio Viejo | Estadio | $1.4B
- L13-23 | Mini Golf Molino | Playa Grande | Gimnasio | $2.2B
- L13-24 | Vóley Arena | Ciudad Diversión | Estadio | $1.6B
- L13-25 | Club de Ajedrez Torre | Costanera | Gimnasio | $2.6B
- L13-26 | Gimnasia Resorte | Centro | Estadio | $1.8B
- L13-27 | Running Club Amanecer | Barrio Viejo | Gimnasio | $3B
- L13-28 | Atletismo Pista | Playa Grande | Estadio | $2.1B
- L13-29 | Club Deportivo Industrial | Polo Industrial | Gimnasio | $3.4B
- L13-30 | Estadio de Barrio | Costanera | Estadio | $2.4B

## Estética y cuidado personal

- L14-01 | Peluquería Tijera de Oro | Barrio Viejo | Peluquería | $1.1K
- L14-02 | Barbería Don Bigote | Centro | Lavandería | $380
- L14-03 | Rulos y Lacios | La Peatonal | Peluquería | $1.3K
- L14-04 | Color Fantasía | Playa Grande | Lavandería | $440
- L14-05 | Estilo Urbano | Barrio Viejo | Peluquería | $1.5K
- L14-06 | Uñas Brillito | Centro | Lavandería | $510
- L14-07 | Salón Espejo | La Peatonal | Peluquería | $1.7K
- L14-08 | Cortes Rápidos | Playa Grande | Lavandería | $580
- L14-09 | Peinados Fiesta | Barrio Viejo | Peluquería | $2K
- L14-10 | Barbería del Puerto | El Puerto | Lavandería | $670
- L14-11 | Spa Playero | Playa Grande | Peluquería | $2.3K
- L14-12 | Perfumería Aroma | Playa Grande | Lavandería | $770
- L14-13 | Maquillaje Artístico Carnaval | Barrio Viejo | Peluquería | $2.6K
- L14-14 | Óptica Mirada | Centro | Lavandería | $890
- L14-15 | Anteojos de Sol Bahía | La Peatonal | Peluquería | $3K
- L14-16 | Lavandería Burbuja | Playa Grande | Lavandería | $1K
- L14-17 | Tintorería Percha | Barrio Viejo | Peluquería | $3.5K
- L14-18 | Lavadero Automático 24 | Centro | Lavandería | $1.2K
- L14-19 | Planchado Vapor | La Peatonal | Peluquería | $4K
- L14-20 | Costurera Hilo Rojo | Playa Grande | Lavandería | $1.4K
- L14-21 | Zapatero Remendón | Barrio Viejo | Peluquería | $4.6K
- L14-22 | Cerrajería Llave Maestra | Centro | Lavandería | $1.6K
- L14-23 | Sastre Alfiler | La Peatonal | Peluquería | $5.2K
- L14-24 | Tatuajes Temporales Calcomanía | Playa Grande | Lavandería | $1.8K
- L14-25 | Peluquería Infantil Globo | Barrio Viejo | Peluquería | $6K
- L14-26 | Estética Loto | Centro | Lavandería | $2.1K
- L14-27 | Salón de la Torre | La Peatonal | Peluquería | $6.9K
- L14-28 | Barbería Estación | Playa Grande | Lavandería | $2.4K
- L14-29 | Arreglos Express | Barrio Viejo | Peluquería | $8K
- L14-30 | Lavandería del Hotel | Centro | Lavandería | $2.7K

## Salud y farmacias

- L15-01 | Hospital Central | Centro | Clínica | $980M
- L15-02 | Clínica Esperanza | Barrio Viejo | Veterinaria | $700M
- L15-03 | Sanatorio del Puerto | El Puerto | Clínica | $1.1B
- L15-04 | Farmacia La Cruz Verde | Playa Grande | Veterinaria | $800M
- L15-05 | Farmacia del Barrio | Distrito Financiero | Clínica | $1.3B
- L15-06 | Farmacia 24 Horas | Centro | Veterinaria | $920M
- L15-07 | Clínica Dental Sonrisa | Barrio Viejo | Clínica | $1.5B
- L15-08 | Centro Médico Sierra | Bosque y Sierra | Veterinaria | $1.1B
- L15-09 | Salita Campo Sur | Campo Sur | Clínica | $1.7B
- L15-10 | Kinesiología Movimiento | Distrito Financiero | Veterinaria | $1.2B
- L15-11 | Nutrición Manzana | Centro | Clínica | $2B
- L15-12 | Enfermería Playa | Playa Grande | Veterinaria | $1.4B
- L15-13 | Clínica Pediátrica Osito | Polo Industrial | Clínica | $2.3B
- L15-14 | Laboratorio Lupa | Playa Grande | Veterinaria | $1.6B
- L15-15 | Óptica Médica Foco | Distrito Financiero | Clínica | $2.6B
- L15-16 | Farmacia Faro | El Puerto | Veterinaria | $1.9B
- L15-17 | Emergencias Sirena | Barrio Viejo | Clínica | $3B
- L15-18 | Helisalud | Polo Industrial | Veterinaria | $2.1B
- L15-19 | Clínica Industrial | Polo Industrial | Clínica | $3.5B
- L15-20 | Centro de Vacunación | Distrito Financiero | Veterinaria | $2.4B
- L15-21 | Ortopedia Paso | Centro | Clínica | $4B
- L15-22 | Farmacia Peatonal | La Peatonal | Veterinaria | $2.8B
- L15-23 | Fonoaudiología Voz | Polo Industrial | Clínica | $4.6B
- L15-24 | Rehabilitación Puente | Playa Grande | Veterinaria | $3.2B
- L15-25 | Posta Aeropuerto | Aeropuerto | Clínica | $5.3B
- L15-26 | Farmacia Costanera | Costanera | Veterinaria | $3.7B
- L15-27 | Consultorios Obelisco | Centro | Clínica | $6.1B
- L15-28 | Hospital de Campaña | Polo Industrial | Veterinaria | $4.3B
- L15-29 | Clínica Las Torres | Playa Grande | Clínica | $7B
- L15-30 | Posta Espacial | Islas y Base Espacial | Veterinaria | $4.9B

## Cines, parques y entretenimiento

- L16-01 | Cine Imperio | Ciudad Diversión | Cine | $60M
- L16-02 | Cine Autocine Luna | Centro | Parque de diversiones | $240M
- L16-03 | Teatro La Máscara | Playa Grande | Museo | $84M
- L16-04 | Parque Aventura Gigante | Costanera | Acuario | $120M
- L16-05 | Montañas Rusas Rayo | Bosque y Sierra | Zoológico / santuario | $170M
- L16-06 | Vuelta al Mundo Faro | El Puerto | Cine | $69M
- L16-07 | Arcade Ficha Libre | Ciudad Diversión | Parque de diversiones | $280M
- L16-08 | Laser Tag Neón | Centro | Museo | $97M
- L16-09 | Karting La Curva | Playa Grande | Acuario | $140M
- L16-10 | Sala de Escape Candado | Costanera | Zoológico / santuario | $200M
- L16-11 | Acuario Azul | La Peatonal | Cine | $79M
- L16-12 | Santuario Selva | Bosque y Sierra | Parque de diversiones | $320M
- L16-13 | Safari Sabana | Ciudad Diversión | Museo | $110M
- L16-14 | Museo de Dinosaurios | Centro | Acuario | $160M
- L16-15 | Museo de Inventos | Playa Grande | Zoológico / santuario | $230M
- L16-16 | Museo del Auto | Costanera | Cine | $91M
- L16-17 | Galería de Arte Pincel | La Peatonal | Parque de diversiones | $370M
- L16-18 | Planetario Cosmos | Bosque y Sierra | Museo | $130M
- L16-19 | Circo de Acróbatas | Ciudad Diversión | Acuario | $180M
- L16-20 | Parque Acuático Tobogán | Centro | Zoológico / santuario | $260M
- L16-21 | Casa Embrujada de Feria | Playa Grande | Cine | $100M
- L16-22 | Pista de Autitos Chocadores | Costanera | Parque de diversiones | $420M
- L16-23 | Calesita Plaza | La Peatonal | Museo | $150M
- L16-24 | Anfiteatro del Río | Costanera | Acuario | $210M
- L16-25 | Karaoke Micrófono | Ciudad Diversión | Zoológico / santuario | $300M
- L16-26 | Trampolines Salto | Centro | Cine | $120M
- L16-27 | Laberinto de Espejos | Playa Grande | Parque de diversiones | $480M
- L16-28 | Mirador 360 | Costanera | Museo | $170M
- L16-29 | Feria Permanente | La Peatonal | Acuario | $240M
- L16-30 | Parque Nevado | Bosque y Sierra | Zoológico / santuario | $340M

## Campos, minas y producción

- L17-01 | Granja La Esperanza | Campo Sur | Granja | $150K
- L17-02 | Chacra El Ombú | Campo Sur | Invernadero | $220K
- L17-03 | Estancia Dos Soles | Costanera | Lechería | $310K
- L17-04 | Tambo La Manchada | Islas y Base Espacial | Pesquería | $430K
- L17-05 | Lechería Vía Láctea | Campo Sur | Aserradero | $620K
- L17-06 | Invernadero Cristal | Bosque y Sierra | Mina | $890K
- L17-07 | Huerta Brote | Costanera | Granja | $180K
- L17-08 | Quinta Los Frutales | Islas y Base Espacial | Invernadero | $250K
- L17-09 | Apiario Panal | Campo Sur | Lechería | $360K
- L17-10 | Arrozal Laguna | Bosque y Sierra | Pesquería | $500K
- L17-11 | Cafetal de la Loma | Costanera | Aserradero | $720K
- L17-12 | Cacaotal Isla | Islas y Base Espacial | Mina | $1M
- L17-13 | Algodonal Blanco | Campo Sur | Granja | $200K
- L17-14 | Molino Harinero | Bosque y Sierra | Invernadero | $290K
- L17-15 | Gallinero Feliz | Costanera | Lechería | $410K
- L17-16 | Pesquera El Anzuelo | Islas y Base Espacial | Pesquería | $570K
- L17-17 | Criadero de Truchas | Campo Sur | Aserradero | $830K
- L17-18 | Muelle Pesquero | El Puerto | Mina | $1.2M
- L17-19 | Aserradero Tronco | Costanera | Granja | $230K
- L17-20 | Forestal Pinar | Bosque y Sierra | Invernadero | $330K
- L17-21 | Mina La Veta | Campo Sur | Lechería | $470K
- L17-22 | Cantera Gris | Bosque y Sierra | Pesquería | $660K
- L17-23 | Mina de Cobre Rojo | Costanera | Aserradero | $950K
- L17-24 | Mina de Gemas Brillo | Islas y Base Espacial | Mina | $1.4M
- L17-25 | Salinas del Sur | Campo Sur | Granja | $270K
- L17-26 | Vivero Forestal | Bosque y Sierra | Invernadero | $380K
- L17-27 | Establo Herradura | Costanera | Lechería | $550K
- L17-28 | Silos del Oeste | Islas y Base Espacial | Pesquería | $760K
- L17-29 | Granja Marina | Campo Sur | Aserradero | $1.1M
- L17-30 | Huerta Orbital | Islas y Base Espacial | Mina | $1.6M

## Oficinas, torres y sedes

- L18-01 | Torre Imperio | Distrito Financiero | Parque tecnológico | $46B
- L18-02 | Torre Faro | El Puerto | Agencia espacial | $65B
- L18-03 | Edificio Obelisco | Centro | Parque tecnológico | $52B
- L18-04 | Centro Empresarial Norte | Islas y Base Espacial | Agencia espacial | $75B
- L18-05 | Oficinas La Colmena | Distrito Financiero | Parque tecnológico | $60B
- L18-06 | Torre Cristal | Centro | Agencia espacial | $86B
- L18-07 | Torre Gemela Este | Polo Industrial | Parque tecnológico | $69B
- L18-08 | Torre Gemela Oeste | Islas y Base Espacial | Agencia espacial | $99B
- L18-09 | Coworking Enchufe | Distrito Financiero | Parque tecnológico | $80B
- L18-10 | Agencia de Publicidad Megáfono | Centro | Agencia espacial | $110B
- L18-11 | Estudio Contable Cuentas | Polo Industrial | Parque tecnológico | $92B
- L18-12 | Consultora Brújula | Islas y Base Espacial | Agencia espacial | $130B
- L18-13 | Laboratorio de Ideas | Distrito Financiero | Parque tecnológico | $110B
- L18-14 | Incubadora Semillero | Centro | Agencia espacial | $150B
- L18-15 | Patentes y Marcas | Polo Industrial | Parque tecnológico | $120B
- L18-16 | Centro de Datos Nube | Islas y Base Espacial | Agencia espacial | $170B
- L18-17 | Sede de Alianzas | Distrito Financiero | Parque tecnológico | $140B
- L18-18 | Torre Marina | Centro | Agencia espacial | $200B
- L18-19 | Torre Mirador | Polo Industrial | Parque tecnológico | $160B
- L18-20 | Edificio Reloj | Islas y Base Espacial | Agencia espacial | $230B
- L18-21 | Oficinas del Puerto | El Puerto | Parque tecnológico | $180B
- L18-22 | Centro de Convenciones | Centro | Agencia espacial | $260B
- L18-23 | Instituto de Robótica | Polo Industrial | Parque tecnológico | $210B
- L18-24 | Observatorio Lente | Islas y Base Espacial | Agencia espacial | $300B
- L18-25 | Centro de Lanzamiento | Islas y Base Espacial | Parque tecnológico | $240B
- L18-26 | Torre de Control | Aeropuerto | Agencia espacial | $350B
- L18-27 | Edificio Fundador | Polo Industrial | Parque tecnológico | $280B
- L18-28 | Torre Neón | Islas y Base Espacial | Agencia espacial | $400B
- L18-29 | Plaza Corporativa | Distrito Financiero | Parque tecnológico | $320B
- L18-30 | Cúpula de Cristal | Centro | Agencia espacial | $460B

## Transporte y logística

- L19-01 | Logística Hormiga | El Puerto | Empresa de logística | $4.1B
- L19-02 | Depósito Central | Centro | Aeropuerto | $34B
- L19-03 | Correo Imperio | Polo Industrial | Puerto de cruceros | $23B
- L19-04 | Paquetería Veloz | Centro | Empresa de logística | $4.7B
- L19-05 | Flete Don Julio | El Puerto | Aeropuerto | $39B
- L19-06 | Terminal de Ómnibus | Aeropuerto | Puerto de cruceros | $26B
- L19-07 | Estación Central de Tren | Centro | Empresa de logística | $5.4B
- L19-08 | Muelle Norte | El Puerto | Aeropuerto | $44B
- L19-09 | Muelle Sur | El Puerto | Puerto de cruceros | $30B
- L19-10 | Terminal de Cruceros | El Puerto | Empresa de logística | $6.2B
- L19-11 | Terminal de Cargas | El Puerto | Aeropuerto | $51B
- L19-12 | Hangar 1 | Aeropuerto | Puerto de cruceros | $35B
- L19-13 | Hangar 2 | Aeropuerto | Empresa de logística | $7.1B
- L19-14 | Aeroclub Cóndor | Aeropuerto | Aeropuerto | $59B
- L19-15 | Helipuerto Centro | Polo Industrial | Puerto de cruceros | $40B
- L19-16 | Ferry La Travesía | Centro | Empresa de logística | $8.2B
- L19-17 | Taxis Amarillo Sol | El Puerto | Aeropuerto | $68B
- L19-18 | Remises Puntual | Aeropuerto | Puerto de cruceros | $46B
- L19-19 | Mensajería en Bici | Polo Industrial | Empresa de logística | $9.4B
- L19-20 | Drones de Reparto | Centro | Aeropuerto | $78B
- L19-21 | Cámaras Frigoríficas | El Puerto | Puerto de cruceros | $53B
- L19-22 | Contenedores Bloque | Aeropuerto | Empresa de logística | $11B
- L19-23 | Grúas Brazo Largo | Polo Industrial | Aeropuerto | $89B
- L19-24 | Estacionamiento Torre | Centro | Puerto de cruceros | $61B
- L19-25 | Alquiler de Autos Llave | El Puerto | Empresa de logística | $12B
- L19-26 | Alquiler de Botes | Aeropuerto | Aeropuerto | $100B
- L19-27 | Teleférico Sierra | Bosque y Sierra | Puerto de cruceros | $70B
- L19-28 | Monorriel Turístico | Centro | Empresa de logística | $14B
- L19-29 | Agencia de Viajes Mapa | El Puerto | Aeropuerto | $120B
- L19-30 | Plataforma Orbital | Islas y Base Espacial | Puerto de cruceros | $81B

## Jugueterías de acción y armerías de fantasía

- L20-01 | Armería El Dardo | Centro | Armería de juguete | $5.8B
- L20-02 | Blasters Don Foam | Polo Industrial | Armería de juguete | $6.6B
- L20-03 | La Pistola de Agua | Ciudad Diversión | Armería de juguete | $7.6B
- L20-04 | Burbujas Tácticas | Bosque y Sierra | Armería de juguete | $8.8B
- L20-05 | Pintura y Puntería | Playa Grande | Armería de juguete | $10B
- L20-06 | Campo de Tiro Diana | Centro | Armería de juguete | $12B
- L20-07 | Arena Salpicón | Polo Industrial | Armería de juguete | $13B
- L20-08 | Gadgets del Inventor | Ciudad Diversión | Armería de juguete | $15B
- L20-09 | Defensa de Locales | Bosque y Sierra | Armería de juguete | $18B
- L20-10 | Alarmas Pip Pip | Playa Grande | Armería de juguete | $20B
- L20-11 | Cámaras Ojo Vivo | Centro | Armería de juguete | $23B
- L20-12 | Perros Guardianes Colmillo Bueno | Polo Industrial | Armería de juguete | $27B
- L20-13 | Robots de Seguridad | Ciudad Diversión | Armería de juguete | $31B
- L20-14 | Torretas Splash | Bosque y Sierra | Armería de juguete | $35B
- L20-15 | Redes y Trampas | Playa Grande | Armería de juguete | $41B
- L20-16 | Escudos Tapa | Centro | Armería de juguete | $47B
- L20-17 | Confeti y Cañones | Polo Industrial | Armería de juguete | $54B
- L20-18 | Slime Lab | Ciudad Diversión | Armería de juguete | $62B
- L20-19 | Rayos Congelantes Pingüino | Bosque y Sierra | Armería de juguete | $71B
- L20-20 | Encogedores Miniatura | Playa Grande | Armería de juguete | $82B
- L20-21 | Jetpacks Burbuja | Centro | Armería de juguete | $94B
- L20-22 | Ganchos Escalada | Polo Industrial | Armería de juguete | $110B
- L20-23 | Botas Resorte | Ciudad Diversión | Armería de juguete | $120B
- L20-24 | Taller de Pieles | Bosque y Sierra | Armería de juguete | $140B
- L20-25 | Arena del Puerto | El Puerto | Armería de juguete | $160B
- L20-26 | Polígono de Dianas Móviles | Centro | Armería de juguete | $190B
- L20-27 | Club de Marcadoras | Polo Industrial | Armería de juguete | $220B
- L20-28 | Globos de Agua Splash | Ciudad Diversión | Armería de juguete | $250B
- L20-29 | Fuerte de Almohadas | Bosque y Sierra | Armería de juguete | $290B
- L20-30 | Museo del Blaster | Playa Grande | Armería de juguete | $330B

## Edificios públicos (no comprables)

- L21-01 | Municipalidad | Centro
- L21-02 | Comisaría 1ª | Barrio Viejo
- L21-03 | Comisaría del Puerto | El Puerto
- L21-04 | Cuartel Central de Bomberos | Centro
- L21-05 | Cuartel de la Sierra | Bosque y Sierra
- L21-06 | Escuela N.º 1 | Polo Industrial
- L21-07 | Colegio del Faro | El Puerto
- L21-08 | Universidad de Puerto Imperio | Barrio Viejo
- L21-09 | Biblioteca Popular | Polo Industrial
- L21-10 | Correo Central | Centro
- L21-11 | Registro de Vehículos | Barrio Viejo
- L21-12 | Tribunal de Comercio | Polo Industrial
- L21-13 | Oficina de Inspección | Centro
- L21-14 | Centro de Jubilados | Barrio Viejo
- L21-15 | Centro Cultural | Polo Industrial
- L21-16 | Jardín de Infantes | Centro
- L21-17 | Oficina de Turismo | Barrio Viejo
- L21-18 | Central de Semáforos | Centro
- L21-19 | Planta de Reciclaje | Centro
- L21-20 | Planta de Agua | Barrio Viejo
- L21-21 | Defensa Civil | Polo Industrial
- L21-22 | Estación Meteorológica | Centro
- L21-23 | Archivo Histórico | Barrio Viejo
- L21-24 | Mercado Municipal | Polo Industrial
- L21-25 | Polideportivo Municipal | Centro
- L21-26 | Refugio de Animales | Barrio Viejo
- L21-27 | Vivero Municipal | Polo Industrial
- L21-28 | Centro de Empleo | Centro
- L21-29 | Sala de Prensa | Barrio Viejo
- L21-30 | Cabildo Viejo | Polo Industrial

## Plazas, parques y naturaleza (no comprables)

- L22-01 | Plaza de la Fundación | Barrio Viejo
- L22-02 | Plaza del Reloj | Centro
- L22-03 | Plazoleta del Ombú | Costanera
- L22-04 | Parque del Lago | Bosque y Sierra
- L22-05 | Parque de la Costa | Playa Grande
- L22-06 | Jardín Botánico | Islas y Base Espacial
- L22-07 | Bosque Encantado | Bosque y Sierra
- L22-08 | Cascada Escondida | Bosque y Sierra
- L22-09 | Mirador del Cóndor | Costanera
- L22-10 | Cerro del Cartel | Bosque y Sierra
- L22-11 | Cueva de los Ecos | Playa Grande
- L22-12 | Laguna de los Patos | Islas y Base Espacial
- L22-13 | Reserva de Humedales | Barrio Viejo
- L22-14 | Playa Central | Playa Grande
- L22-15 | Playa de los Médanos | Playa Grande
- L22-16 | Bahía Escondida | Bosque y Sierra
- L22-17 | Isla de los Loros | Islas y Base Espacial
- L22-18 | Isla Tortuga | Islas y Base Espacial
- L22-19 | Arrecife Azul | Barrio Viejo
- L22-20 | Rosedal | Centro
- L22-21 | Paseo de los Faroles | El Puerto
- L22-22 | Skate Plaza | Bosque y Sierra
- L22-23 | Plaza de Juegos | Playa Grande
- L22-24 | Campo de Girasoles | Islas y Base Espacial
- L22-25 | Sendero del Río | Costanera
- L22-26 | Valle Nevado | Bosque y Sierra
- L22-27 | Géiser Dormido | Costanera
- L22-28 | Arboleda Milenaria | Bosque y Sierra
- L22-29 | Península del Faro | El Puerto
- L22-30 | Dunas Doradas | Islas y Base Espacial

## Monumentos e íconos (no comprables)

- L23-01 | Obelisco de los Comerciantes | Centro
- L23-02 | Estatua del Fundador | Costanera
- L23-03 | Torre Mirador | Bosque y Sierra
- L23-04 | Puente Colgante | El Puerto
- L23-05 | Faro del Fin del Puerto | El Puerto
- L23-06 | Reloj de la Estación | Centro
- L23-07 | Arco de Bienvenida | Costanera
- L23-08 | Fuente de las Monedas | Bosque y Sierra
- L23-09 | Monumento al Kiosquero | El Puerto
- L23-10 | Ancla Gigante | Distrito Financiero
- L23-11 | Molino Histórico | Centro
- L23-12 | Locomotora Museo | Costanera
- L23-13 | Cartel Puerto Imperio | Bosque y Sierra
- L23-14 | Globo Terráqueo | El Puerto
- L23-15 | Cohete Conmemorativo | Distrito Financiero
- L23-16 | Paseo de las Estrellas | Centro
- L23-17 | Mural de los Vecinos | Costanera
- L23-18 | Escultura del Carpincho | Bosque y Sierra
- L23-19 | Puente de los Candados | El Puerto
- L23-20 | Rueda Antigua | Distrito Financiero
- L23-21 | Cúpula Dorada | Centro
- L23-22 | Torre del Agua | Costanera
- L23-23 | Anfiteatro Romano de Feria | Bosque y Sierra
- L23-24 | Barco Hundido | El Puerto
- L23-25 | Campana del Puerto | El Puerto
- L23-26 | Pirámide de Cajas | Centro
- L23-27 | Reloj de Sol | Costanera
- L23-28 | Arco del Triunfo Comercial | Bosque y Sierra
- L23-29 | Faro de la Sierra | El Puerto
- L23-30 | Llave de la Ciudad | Distrito Financiero

## Calles y avenidas (no comprables)

- L24-01 | Avenida del Fundador | Centro
- L24-02 | Avenida Imperio | Barrio Viejo
- L24-03 | Calle del Kiosco | La Peatonal
- L24-04 | Calle Limonada | Paseo Gastronómico
- L24-05 | Peatonal Vidrieras | La Peatonal
- L24-06 | Avenida Costanera | Costanera
- L24-07 | Boulevard de las Palmeras | Centro
- L24-08 | Calle de los Hornos | Barrio Viejo
- L24-09 | Pasaje Doña Rosa | La Peatonal
- L24-10 | Calle del Yunque | Paseo Gastronómico
- L24-11 | Avenida de las Fábricas | Costanera
- L24-12 | Ruta del Campo | Campo Sur
- L24-13 | Camino de la Sierra | Bosque y Sierra
- L24-14 | Calle Neón | Barrio Viejo
- L24-15 | Avenida Financiera | La Peatonal
- L24-16 | Muelle Largo | El Puerto
- L24-17 | Autopista Anillo Norte | Costanera
- L24-18 | Autopista Anillo Sur | Polo Industrial
- L24-19 | Autopista Anillo Este | Centro
- L24-20 | Autopista Anillo Oeste | Barrio Viejo
- L24-21 | Puente Viejo | La Peatonal
- L24-22 | Puente Nuevo | Paseo Gastronómico
- L24-23 | Puente del Puerto | El Puerto
- L24-24 | Túnel del Cerro | Bosque y Sierra
- L24-25 | Calle del Reloj | Centro
- L24-26 | Pasaje de los Gatos | Barrio Viejo
- L24-27 | Diagonal del Comercio | La Peatonal
- L24-28 | Avenida Aeropuerto | Aeropuerto
- L24-29 | Calle Cometa | Costanera
- L24-30 | Paseo de los Sabores | Polo Industrial

## Lugares secretos (no comprables)

- L25-01 | Túnel bajo el Banco | Barrio Viejo
- L25-02 | Cueva tras la cascada | Bosque y Sierra
- L25-03 | Bodega del barco hundido | El Puerto
- L25-04 | Local del primer magnate | Distrito Financiero
- L25-05 | Subte fantasma | Islas y Base Espacial
- L25-06 | Azotea de los gatos | Barrio Viejo
- L25-07 | Taller abandonado de Tito | Bosque y Sierra
- L25-08 | Guarida de la Banda del Antifaz | El Puerto
- L25-09 | Isla sin mapa | Islas y Base Espacial
- L25-10 | Sala de control del faro | Islas y Base Espacial
- L25-11 | Cámara de las monedas | Barrio Viejo
- L25-12 | Jardín en la terraza | Bosque y Sierra
- L25-13 | Laboratorio secreto | El Puerto
- L25-14 | Cine enterrado | Distrito Financiero
- L25-15 | Vagón olvidado | Islas y Base Espacial
- L25-16 | Buzón que habla | Barrio Viejo
- L25-17 | Puerta del reloj | Bosque y Sierra
- L25-18 | Cabaña del ermitaño | El Puerto
- L25-19 | Hangar cerrado | Aeropuerto
- L25-20 | Submarino encallado | Islas y Base Espacial
- L25-21 | Cripta de planos | Barrio Viejo
- L25-22 | Sala de trofeos oculta | Bosque y Sierra
- L25-23 | Mirador invisible | El Puerto
- L25-24 | Tobogán clandestino | Distrito Financiero
- L25-25 | Mercado nocturno | Islas y Base Espacial
- L25-26 | Estudio de radio viejo | Barrio Viejo
- L25-27 | Invernadero perdido | Bosque y Sierra
- L25-28 | Garaje del auto clásico | El Puerto
- L25-29 | Base lunar de juguete | Distrito Financiero
- L25-30 | Oficina de Don Acapara | Islas y Base Espacial

---

# EMPEZÁ ASÍ
No escribas código todavía. Respondé con: (1) los 5 riesgos más grandes que ves en esta especificación y cómo los reducirías; (2) las preguntas que necesitás que conteste; (3) el plan y la lista de archivos de la Fase 0.
