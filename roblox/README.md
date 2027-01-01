# Imperio Tycoon · Puerto Imperio

12 negocios y una ciudad con 14 barrios.

## Abrirlo (PC o Mac con Roblox Studio)

1. Descargá `ImperioTycoon.rbxlx` y abrilo con doble clic. Cerrá la versión anterior: es un archivo nuevo.
2. Apretá **Play**. En modo edición se ve toda la ciudad, pero no las parcelas: se arman al jugar.
3. Para que el progreso se guarde: publicá el juego (`File > Publish to Roblox`) y activá
   `Game Settings > Security > Enable Studio Access to API Services`.
   Sin eso, la consola avisa "el progreso NO se guarda" y el juego funciona igual.
4. Antes de publicar para otros: `Game Settings > Places > Server Size = 8`
   (hay 8 parcelas; un jugador de más es expulsado).

## Trabajar directo en Studio con Claude

Una sesión en la nube no puede tocar tu Studio. Para que Claude edite el lugar abierto, tiene que
correr en tu PC:

1. En Studio: abrí **Assistant**, botón **…**, **Manage MCP Servers**, y activá
   **Enable Studio as MCP server**.
2. En **Quick connect** activá **Claude Code** (si no aparece, instalalo y reiniciá Studio).
   A mano, en el Símbolo del sistema (cmd):

```bash
claude mcp add --scope user Roblox_Studio -- cmd.exe /c %LOCALAPPDATA%\Roblox\mcp.bat
```

3. Abrí una sesión nueva de Claude Code en tu PC (el MCP se carga al iniciar) y pegale:

> Cloná https://github.com/maxplay20252011/maximo, rama `claude/friendly-planck-86i0zo`.
> Leé `roblox/README.md` y decime la ruta de `ImperioTycoon.rbxlx` para que lo abra en Studio.
> Después, con el MCP de Roblox Studio: dale Play, revisá la consola, sacá capturas y arreglá lo
> que falle. Los cambios van en el código del repo, no solo en Studio.

El MCP puede leer y modificar cualquier lugar que abras en Studio: conectá solo clientes de confianza.

Fuente: [guía oficial de Roblox](https://create.roblox.com/docs/studio/mcp). El comando manual lo armé
a partir del que da la guía; no lo pude ejecutar.

## Qué deberías ver

| Momento | Qué pasa |
|---|---|
| Al entrar | Aparecés frente a tu puesto de limonada, con un cliente y "¡Tocá para servir!" |
| 3 toques (tecla E o el botón en pantalla) | Vendés un vaso: +$6 |
| Juntás $30 | El botón **Imperio** cambia a **¡Comprar!** |
| Panel **Imperio** | Lista de 12 negocios: abrir, mejorar x1 / x10 / Máx, contratar |
| **Mapa** | Viaja a cualquiera de los 14 barrios |
| **Mi negocio** / **Correr** | Volver a tu parcela / el doble de velocidad |
| Nivel 10, 25 y 50 | El puesto gana paredes, planta alta y corona |
| Con empleado | Cobra solo al 80%; atenderlo vos suma propina |
| En la calle | Autos y peatones de adorno; día y noche cada 20 minutos |

## Los negocios

| Mecánica | Negocios |
|---|---|
| Tocar varias veces | Limonada, Heladería, Tienda de ropa, Librería |
| Reponer antes de que se vacíe | Kiosco, Verdulería, Zapatería, Juguetería |
| Empezar y cortar a tiempo | Panadería, Lavadero de autos, Lavandería, Peluquería |

## El mundo

Barrio Viejo (las 8 parcelas), Centro, La Peatonal, Paseo Gastronómico, Costanera, Campo Sur,
Bosque y Sierra, Polo Industrial, Playa Grande, Ciudad Diversión, Distrito Financiero, El Puerto,
Aeropuerto e Islas. Son 15 veces más tierra que la primera versión (19 contando el mar).

Los **lotes libres** son espacio reservado: todavía no se pueden comprar ni construir.
Los edificios de la ciudad son decorado: no se entra.

Está definido en `world/Layout.luau` (cada barrio es una carpeta en el Explorer). Para cambiarlo:

```bash
lune run tools/world
```

```bash
rojo build -o ImperioTycoon.rbxlx
```

**Ojo:** lo que muevas a mano en Studio no vuelve a este código. Un archivo nuevo generado desde
acá no lo va a tener.

## Probar en celular

Publicá el juego y entrá desde la app de Roblox. Revisá: que el panel **Imperio** se lea,
que no tape el joystick ni el salto, y que los botones se toquen sin errar.
**Esto no lo pude probar**: no hay forma de correr Roblox fuera de Studio.

## Desarrollo

Con [Rojo](https://rojo.space):

```bash
rojo serve
```

```bash
rojo build -o ImperioTycoon.rbxlx
```

Pruebas (con [Lune](https://github.com/lune-org/lune)):

```bash
lune run tests/run
```

Dónde está cada cosa:

- `src/shared/Config/`: negocios (un archivo cada uno), barrios, rutas de tránsito y precios.
  La parcela tiene 12 lotes y están los 12 ocupados.
- `src/shared/Decor.luau`: los adornos de cada puesto.
- `src/shared/Rules.luau`: reglas, sin APIs de Roblox.
- `src/server/`: guardado, parcelas y red. El cliente nunca manda montos.
- `src/client/`: pantalla, efectos y tránsito.

## No incluido todavía

Los negocios 13 a 62, comprar lotes, vehículos manejables, armas y ladrones, misiones, ganancias
offline, cadena de suministro, compras con Robux, modelos 3D (todo son bloques) y música.

## Sin verificar

- Nada se ejecutó en Roblox Studio: las pruebas usan servicios simulados.
- Rendimiento en celular con la ciudad entera (unas 3.600 piezas, con streaming).
- El ritmo de juego se simuló solo hasta el tercer negocio. Los precios de empleado 4 a 12 son míos.
- No hay chequeo de tipos de Luau (`--!strict`): abrí **View > Script Analysis** en Studio.
- Falta probar con 2 o más jugadores (**Test > Clients and Servers**).
