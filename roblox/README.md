# Imperio Tycoon · Versión 0

Prototipo de 3 negocios: Puesto de limonada, Kiosco y Panadería.

## Abrirlo (PC o Mac con Roblox Studio)

1. Descargá `ImperioTycoon.rbxlx` y abrilo con doble clic.
2. Apretá **Play**. En modo edición vas a ver solo el piso verde: las parcelas se arman al jugar.
3. Para que el progreso se guarde: publicá el juego (`File > Publish to Roblox`) y activá
   `Game Settings > Security > Enable Studio Access to API Services`.
   Sin eso, la consola avisa "el progreso NO se guarda" y el juego funciona igual.
4. Antes de publicar para otros: `Game Settings > Places > Server Size = 8`
   (hay 8 parcelas; un jugador de más es expulsado).

## Qué deberías ver

| Momento | Qué pasa |
|---|---|
| Al entrar | Aparecés frente a tu puesto de limonada, con un cliente y "¡Tocá para servir!" |
| 3 toques (tecla E o el botón en pantalla) | Vendés un vaso: +$6 |
| Juntás $30 | El botón **Imperio** cambia a **¡Comprar!** |
| Panel **Imperio** | Cartel, mejorar x1 / x10 / Máx, abrir el siguiente negocio, contratar |
| Botón **Ir a mi negocio** | Volvés a tu parcela |
| Kiosco | Los clientes vacían la góndola; si no reponés, deja de cobrar |
| Panadería | Un toque empieza a hornear, otro la saca. Verde = perfecto; tarde = se quema |
| Con empleado | Cobra solo al 80%; atenderlo vos suma propina |
| Salir y volver | Conservás plata, niveles y empleados (si activaste el paso 3) |

## El mundo (Puerto Imperio, primer barrio)

Calles, plaza con fuente y torre del reloj, casas, arco de entrada, parque, puerto con muelle, barco
y faro. Se ve en Studio sin apretar Play (las parcelas aparecen al jugar).

Está definido en `world/Layout.luau`. Para cambiarlo:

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

- `src/shared/Config/`: números del juego. Un negocio nuevo con una mecánica existente
  (`taps`, `stock`, `bake`) es un archivo en `Config/Businesses`. La parcela tiene 3 lugares:
  para un cuarto negocio hay que ampliar `PlotService`.
- `src/shared/Rules.luau`: reglas, sin APIs de Roblox.
- `src/server/`: guardado, parcelas y red. El cliente nunca manda montos.
- `src/client/`: pantalla y efectos.

## No incluido en la V0

El resto de la ciudad, vehículos, armas y ladrones, misiones, ganancias offline, cadena de suministro,
compras con Robux, modelos 3D (todo son bloques) y música. Los dos sonidos son los incluidos en
Roblox; no los pude escuchar (se cambian en `WorldController.luau`).

## Sin verificar

- Nada se ejecutó en Roblox Studio: las pruebas usan servicios simulados.
- No hay chequeo de tipos de Luau (`--!strict`): abrí **View > Script Analysis** en Studio.
- Falta probar con 2 o más jugadores (**Test > Clients and Servers**).
