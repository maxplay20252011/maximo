# Imperio Tycoon · Versión 0 (diseño aprobado)

Fuente: `Imperio_Tycoon_Roblox.docx` (documento de diseño del dueño del proyecto).
Aprobado en conversación el 2027-01-01.

## Intención
Prototipo jugable de 3 negocios para comprobar si el núcleo es divertido antes de
sumar los otros 59. Meta final supuesta: publicarlo y que la gente vuelva.

## Objetivos
- Limonada, Kiosco y Panadería: atender, abrir, mejorar (50 niveles), contratar.
- Parcela propia por jugador (hasta 8), pantalla para celular, guardado con bloqueo de sesión.
- Entrega en `roblox/`: proyecto Rojo y un `.rbxlx` que se abre directo en Studio.

## No entra
Ciudad, vehículos, armas, ladrones, misiones, ganancias offline, cadena de suministro,
compras con Robux, modelos 3D (son bloques de colores). No se toca el juego HTML existente.

## Restricciones
- Servidor autoritativo. El cliente nunca manda montos. Cada remoto valida tipo y frecuencia;
  cada acción en el mundo valida dueño y distancia.
- Nada de azar, alcohol, sangre ni texto libre de jugadores.
- Agregar un negocio = un archivo en `Config/Businesses` (más su mecánica si es nueva).
- Textos en español; código e identificadores en inglés.

## Reglas de juego
Fórmulas del documento: `ingreso_base(i)=r2(2*1.42^(i-1))`,
`costo(i)=r2(suma_ingresos_anteriores*55*1.085^(i-2))`,
`mejora(i,n)=max(1,costo(i) o 25)*0.08*1.14^n`, ingreso +10% por nivel, x2 en 25 y 50.

Lo que el documento no definía (decisiones propias, ajustables en `Config/Balance`):

| Negocio | Sin empleado | Con empleado (propina) |
|---|---|---|
| Limonada | 3 toques = 1 vaso (3 s de ingreso); 1,5 s hasta el próximo cliente | cobra solo; cada vaso a mano suma 50% |
| Kiosco | un cliente cada 2 s se lleva 1 de 6 unidades y paga 2 s de ingreso; reponer llena | cobra solo; reponer con 2 o menos suma propina |
| Panadería | hornear y sacar: 2,5–4 s perfecto (x1,5), 4–5,5 s normal, después se quema | cobra solo; hornear a mano suma 50% |

Los precios de contratación se fijan simulando una partida, buscando: Kiosco cerca de 1:00,
primer empleado cerca de 2:30, Panadería cerca de 4:00.

## Enfoques considerados
1. **Proyecto Rojo + `.rbxlx` generado** (elegido): versionable y se abre con doble clic.
2. Pegar scripts a mano en Studio: sin instalar nada, pero fácil de romper.
3. Construir los 62 negocios de una: descartado por el propio documento.

## Verificación
Lógica, economía, guardado y arranque se prueban fuera de Roblox con Lune.
Lo que no se puede verificar acá: sensación de juego, disposición de pantalla en un
celular real y DataStore real. Esa prueba es manual, en Studio.

## Cambios posteriores (tras leer `PROMPT_GIGANTE.md`, fases 0 y 1)
Reemplazan lo de arriba donde se contradigan.

- El empleado rinde 80% de la calidad máxima (no 100%). La propina a mano sigue en 50%.
- Mejorar x1, x10 (todo o nada) y Máx.
- Cartel de la limonada: $30, +25% de ingreso y clientes cada 0,8 s.
- Precios de empleado: limonada $280, kiosco $500, panadería $1200.
- Botón "Ir a mi negocio", aviso de compra disponible, animación y sonido al construir.
- Acciones de red declaradas y validadas en `Net.luau`; los pedidos inválidos se cuentan.
- Ritmo de la simulación (jugador que nunca duda): cartel 0:20, Kiosco 0:48, primer empleado 2:05,
  Panadería 2:26. Una persona real tarda más; falta medirlo.
- No se implementó `Init()`/`Start()` por servicio: con dos servicios no aporta. Revisar en Fase 2.
- A pedido del dueño se sumó un primer barrio (`roblox/world/`), generado desde datos. Las casas son
  decorado: no se entra ni se compran.
- A pedido del dueño ("agrandámela mínimo por 10"): la ciudad pasa a 14 barrios (15 veces más tierra),
  con lotes libres reservados, y el juego a 12 negocios. Parcelas de 12 lotes, mapa para viajar,
  botón de correr, tránsito y peatones solo del lado del cliente, y ciclo día/noche.
