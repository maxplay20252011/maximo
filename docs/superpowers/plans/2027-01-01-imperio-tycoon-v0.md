# Imperio Tycoon V0 Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: superpowers:executing-plans. Steps use checkbox syntax.

**Goal:** Prototipo jugable de 3 negocios, entregado como proyecto Rojo y `.rbxlx`.

**Architecture:** Reglas y economía en módulos puros (`shared`), sin APIs de Roblox, probados con Lune.
El servidor es autoritativo y solo traduce eventos a `Rules`; el cliente dibuja estado.

**Tech Stack:** Luau `--!strict`, Rojo, Lune (solo para pruebas), DataStore.

**Spec:** `docs/superpowers/specs/2027-01-01-imperio-tycoon-v0-design.md`

## Global Constraints
- Todo dentro de `roblox/`; no tocar `index.html` ni `BMR_JUEGO_v5.html`.
- El cliente nunca manda montos. Validar tipo, frecuencia, dueño y distancia.
- Textos en español; identificadores en inglés. Botones de 44 px o más; no tapar joystick ni salto.
- Hasta 8 parcelas. StreamingEnabled activado.

## Review Focus
1. Falla al leer DataStore → nunca pisar datos guardados; fuera de Studio, expulsar (Task 3).
2. Jugador que sale mientras carga, o reentra mientras se guarda → lock liberado, sin pérdida (Task 3 y 4).
3. Remoto falsificado (nil, NaN, id inventado, spam) → rechazado sin errores (Task 4).
4. Accionar la parcela ajena o desde lejos → sin efecto (Task 4).
5. Un jugador se va → su parcela queda limpia para el siguiente (Task 4).

---

### Task 1: Economía, configuración y formato
**Files:** `roblox/src/shared/{Economy,Format,Catalog}.luau`, `roblox/src/shared/Config/{Balance.luau,Businesses/{Lemonade,Kiosk,Bakery}.luau}`, `roblox/tests/{run,economy.spec}.luau`
**Produces:** `Economy.round2(x)`, `baseIncome(order)`, `cost(order)`, `income(order, level)`, `upgradeCost(order, level)`;
`Format.money(n) -> string`; `Catalog.list` (ordenada), `Catalog.byId`; definición
`{id, order, name, mechanic = "taps"|"stock"|"bake", hireCost, actionSeconds, color, action}`.

- [ ] Tests: base = 2, 2.8, 4; costo = 0, 110, 290; ingreso(1,25) = 14; ingreso(1,50) = 48; mejora(1,0) = 2;
      `money(999)="$999"`, `money(1500)="$1.5K"`, `money(999999)="$999K"`, `money(149.9)="$149"`.
- [ ] Verlos fallar, implementar, verlos pasar (`lune run tests/run`), commit.

### Task 2: Reglas de juego y balance
**Files:** `roblox/src/shared/{Rules,Goals}.luau`, `roblox/tests/{rules,balance}.spec.luau`
**Consumes:** Task 1.
**Produces:** `Rules.newProfile()`, `newRuntime()`, `open(profile, runtime, id)`, `upgrade(profile, id)`,
`hire(profile, id)` (las tres `-> ok, reason?`), `interact(profile, runtime, id, now) -> {kind, amount}`,
`tick(profile, runtime, now) -> earned`, `perSecond(profile)`;
`Goals.next(profile) -> {kind, id, cost, text}?`.
`kind`: progress, sale, tip, restock, bake_start, early, perfect, ok, burnt, wait, invalid.

- [ ] Tests según la tabla del diseño (3 toques, cooldown 1,5 s, stock 6 / 2 s, ventanas 2,5 / 4 / 5,5 s,
      propina 50%), compras sin plata, tope de nivel 50, orden de apertura.
- [ ] Bot que juega por las reglas: Kiosco 0:40-1:40, primer empleado 1:45-3:30, Panadería 2:30-5:00.
      Ajustar `hireCost` hasta cumplir; si no se puede sin tocar fórmulas, reportarlo.
- [ ] Commit.

### Task 3: Guardado
**Files:** `roblox/src/server/Services/DataService.luau`, `roblox/tests/data.spec.luau`
**Produces:** `DataService.new({store, serverId, clock, sleep, guid, lockTimeout?, retries?, retryDelay?})`;
`:load(userId) -> profile?, session | reason`; `:save(userId, session, profile, release) -> boolean`.
`store:UpdateAsync(key, transform)` como `GlobalDataStore`.

- [ ] Tests: ida y vuelta; segundo servidor recibe "locked"; lock vencido se toma; sesión robada no
      escribe; error del store devuelve "error" sin escribir; dato de versión futura no se carga;
      datos corruptos (cash NaN o negativo, nivel 999) se sanean; negocios desconocidos se conservan.
- [ ] Commit.

### Task 4: Servidor y cliente
**Files:** `roblox/src/shared/{Net,RateLimiter}.luau`, `roblox/src/server/{Main.server.luau,Services/{GameService,PlotService,MemoryStore}.luau}`,
`roblox/src/client/{Main.client.luau,Controllers/{UIController,WorldController}.luau}`, `roblox/tests/{harness,boot.spec}.luau`
**Consumes:** Tasks 1-3.
**Produces:** remotos `Action(action, id)` con action en `ready|open|upgrade|hire`, `State(snapshot)`, `Feedback(id, result)`;
`snapshot = {cash, perSecond, businesses, runtime}`.

- [ ] Arnés: arranca el proyecto con servicios de Roblox simulados (`default.project.json` define el árbol).
- [ ] Tests: entra, sirve 3 veces y cobra; abre, contrata, sale y reentra con todo; parcela ajena y lejos
      sin efecto; remoto basura no rompe; salir durante la carga libera; parcela limpia al reusarla;
      el cliente arranca, recibe estado y sus botones mandan la acción correcta.
- [ ] Commit.

### Task 5: Entrega
**Files:** `roblox/{default.project.json,README.md,ImperioTycoon.rbxlx}`
- [ ] `rojo build -o ImperioTycoon.rbxlx`; releer el archivo y comprobar que cada módulo está en su lugar.
- [ ] README: abrir, probar (lista de qué debería verse), publicar (8 jugadores, DataStore), límites.
- [ ] Suite completa en verde, revisión del diff, commit, push a `claude/friendly-planck-86i0zo`.

---

**Nota de cierre:** ver "Cambios posteriores" en el diseño: varios valores de este plan quedaron reemplazados.

