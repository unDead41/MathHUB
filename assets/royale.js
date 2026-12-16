(()=>{var We=`:host {
  --ink: #112348;
  --paper: #fff;
  --soft: #eff4ff;
  --line: #dfe6f3;
  --muted: #566681;
  --on: white;
  --sky: #f5f7fe;
  --grid: #3564d709;
  --blue: #2456e6;
  --mint: #008566;
  --violet: #7846d7;
  --red: #cc3652;
  --gold: #ad6200;
  --tint: color-mix(in srgb, var(--accent) 8%, var(--paper));
  display: block;
  position: relative;
  overflow: hidden;
  background-color: var(--sky);
  background-image:
    linear-gradient(var(--grid) 1px, transparent 1px),
    linear-gradient(90deg, var(--grid) 1px, transparent 1px);
  background-size: 40px 40px;
  color: var(--ink);
  font:
    500 15px/1.4 'Royale Inter',
    system-ui,
    sans-serif;
  font-variant-numeric: tabular-nums;
  touch-action: none;
  user-select: none;
  -webkit-tap-highlight-color: transparent;
}
:host([dark]) {
  --paper: #151f37;
  --ink: #edf3ff;
  --soft: #203457;
  --line: #354359;
  --muted: #bfcbdf;
  --on: #112348;
  --sky: #0c1426;
  --grid: #91acff0b;
  --blue: #8db3ff;
  --mint: #61e1bc;
  --violet: #c2a6ff;
  --red: #ff8798;
  --gold: #ffce62;
}
:host([contrast]) {
  --line: var(--ink);
  --muted: var(--ink);
  --grid: transparent;
}
* {
  box-sizing: border-box;
}
[hidden] {
  display: none !important;
}
main {
  display: grid;
  height: 100%;
  position: relative;
  isolation: isolate;
  --pad: max(2vw, (100vw - 1510px) / 2);
  --side: clamp(198px, 17vw, 256px);
  grid-template-columns: var(--pad) var(--side) minmax(0, 1fr) var(--side) var(--pad);
  grid-template-rows: auto minmax(0, 1fr) minmax(0, 1fr);
}
header,
.logo,
.move,
.skill,
#alive,
#time,
.person,
nav,
.code,
.lane,
.titles {
  display: flex;
  align-items: center;
  gap: 10px;
}
header {
  grid-column: 1/-1;
  padding: 12px max(4vw, (100vw - 1180px) / 2);
  background: var(--paper);
  border-bottom: 1px solid var(--line);
  gap: 14px;
  min-height: 70px;
}
.logo {
  font-size: 25px;
  font-weight: 780;
  letter-spacing: -1.15px;
  gap: 8px;
}
.logo span {
  color: var(--accent);
}
.logo img {
  object-fit: contain;
}
.game-name {
  font-size: 17px;
  font-weight: 660;
  letter-spacing: -0.4px;
  padding-left: 22px;
  margin-left: 8px;
  border-left: 1px solid var(--line);
}
.spacer {
  flex: 1;
}
#alive,
#time {
  font-size: 17px;
  line-height: 1.2;
  font-weight: 680;
  gap: 6px;
}
#time {
  color: var(--accent);
  padding: 10px 14px;
  background: var(--tint);
  border-radius: 14px;
  min-width: 92px;
  justify-content: center;
}
#time.urgent {
  background: #ffdee4;
  color: #a51635;
}
#alive small {
  font-size: 15px;
  color: var(--muted);
  letter-spacing: 0;
  margin-left: -4px;
  font-weight: 570;
}
#alive svg {
  color: var(--muted);
}
button {
  font: inherit;
  line-height: 1.2;
  font-weight: 680;
  cursor: pointer;
  border-radius: 13px;
  border: 1px solid var(--line);
  padding: 11px 17px;
  color: var(--accent);
  background: var(--paper);
  min-height: 44px;
  touch-action: manipulation;
}
button:hover {
  background: var(--tint);
}
button:active {
  transform: scale(0.96);
}
button:focus-visible {
  outline: 3px solid var(--accent);
  outline-offset: 2px;
}
button:disabled {
  cursor: default;
  color: var(--muted);
  background: var(--sky);
}
.square {
  color: var(--muted);
  width: 44px;
  padding: 0;
  display: grid;
  place-items: center;
}
.paper {
  background: var(--paper);
  border: 1px solid var(--line);
  border-radius: 21px;
  box-shadow: 0 6px 22px #17356608;
  padding: clamp(15px, 1.45vw, 24px);
}
.mission,
.probability {
  grid-row: 2;
  align-self: start;
  margin-top: var(--board-inset, 24px);
}
.mission,
.move {
  grid-column: 2;
}
.probability,
.skills {
  grid-column: 4;
}
.titles {
  flex-direction: column;
  align-items: start;
  gap: 7px;
}
.titles strong {
  font-size: clamp(19px, 1.52vw, 24px);
  letter-spacing: -0.65px;
  line-height: 1.2;
}
small {
  display: block;
  font-size: 12px;
  text-transform: uppercase;
  font-weight: 750;
  letter-spacing: 1px;
  color: var(--accent);
}
#steps {
  display: flex;
  gap: 6px;
  margin-top: 16px;
}
#steps i {
  height: 5px;
  flex: 1;
  background: var(--line);
  border-radius: 5px;
}
#steps i:first-child,
#steps.step2 i:nth-child(2),
#steps.step3 i {
  background: var(--accent);
}
#guide {
  margin: 15px 0 0;
  font-size: 14px;
  color: var(--muted);
  line-height: 1.55;
}
.paper h3 {
  margin: 0 0 12px;
  font-size: 16px;
  letter-spacing: -0.4px;
  font-weight: 710;
}
#odds {
  display: grid;
  gap: 7px;
}
.lane {
  --tone: var(--blue);
  background: color-mix(in srgb, var(--tone) 7%, var(--paper));
  border-radius: 12px;
  padding: 9px 11px;
  font-weight: 610;
  font-size: 14px;
  gap: 8px;
  line-height: 1.28;
}
.lane-1-1,
.lane-2-3,
.lane-3-1 {
  --tone: var(--mint);
}
.lane-1-2,
.lane-3-2 {
  --tone: var(--violet);
}
.lane-2-1 {
  --tone: var(--red);
}
.lane-2-2 {
  --tone: var(--gold);
}
.lane i {
  background: var(--tone);
  border-radius: 50%;
  width: 9px;
  height: 9px;
}
.lane b {
  margin-left: auto;
  color: var(--tone);
  font-size: 17px;
  letter-spacing: -0.35px;
}
#leaders {
  margin-top: 10px;
  display: flex;
  gap: 4px;
  align-items: center;
  flex-wrap: wrap;
  font-size: 13px;
  border-top: 1px solid var(--line);
  padding-top: 9px;
}
#leaders b,
#leaders svg {
  color: var(--gold);
}
#leaders span {
  flex-basis: 100%;
  color: var(--muted);
  overflow: hidden;
  text-overflow: ellipsis;
  white-space: nowrap;
}
canvas {
  width: 100%;
  height: 100%;
  grid-column: 3;
  grid-row: 2/4;
  min-height: 0;
  min-width: 0;
  touch-action: none;
  cursor: crosshair;
}
footer {
  display: contents;
}
.move,
.skills {
  grid-row: 3;
  align-self: end;
  margin-bottom: var(--board-inset, 24px);
}
.move {
  flex-direction: column;
  justify-content: center;
  gap: 12px;
}
#stick {
  width: 106px;
  aspect-ratio: 1;
  flex-shrink: 0;
  display: grid;
  place-items: center;
  position: relative;
  border: 1.5px solid color-mix(in srgb, var(--accent) 32%, var(--paper));
  border-radius: 50%;
  background: var(--tint);
  touch-action: none;
  cursor: grab;
  box-shadow: inset 0 3px 10px #38528a12;
}
#stick:before,
#stick:after {
  content: '';
  position: absolute;
  inset: 9%;
  background: linear-gradient(transparent 49%, var(--accent) 49% 51%, transparent 51%);
  opacity: 0.35;
}
#stick:after {
  transform: rotate(90deg);
}
#stick i {
  width: 44%;
  aspect-ratio: 1;
  border-radius: 50%;
  background: linear-gradient(155deg, color-mix(in srgb, var(--accent) 76%, white), var(--accent));
  box-shadow:
    0 4px 9px #21409236,
    inset 0 2px 0 #ffffff45;
  z-index: 1;
}
.keys {
  display: flex;
  gap: 8px;
  font-size: 12px;
  font-weight: 650;
  color: var(--muted);
  align-items: center;
  justify-content: center;
  flex-wrap: wrap;
}
.keys b {
  width: 100%;
  text-align: center;
  font-size: 15px;
  color: var(--ink);
}
.keys span,
kbd {
  font:
    650 12px 'Royale Inter',
    sans-serif;
  border: 1px solid var(--line);
  background: var(--paper);
  color: var(--muted);
  padding: 4px 6px;
  border-radius: 7px;
}
.skills {
  display: grid;
  gap: 9px;
}
.skills h3 {
  margin-bottom: 3px;
}
.skill {
  padding: 10px 9px;
  gap: 6px;
  font-size: 14px;
  min-height: 51px;
  font-weight: 650;
}
.skill svg {
  flex-shrink: 0;
}
.skill:enabled {
  background: var(--tint);
  border-color: transparent;
}
.skill:enabled:hover {
  border-color: var(--accent);
}
.skill:enabled:last-child {
  background: var(--accent);
  color: var(--on);
}
.skill.active {
  background: #d7fae9;
  color: #007454;
}
.skill kbd {
  margin-left: auto;
  font-size: 11px;
  white-space: nowrap;
}
#shade {
  position: absolute;
  inset: 0;
  z-index: 3;
  background: color-mix(in srgb, var(--sky) 76%, transparent);
  display: grid;
  place-items: center;
  padding: 16px;
  backdrop-filter: blur(6px);
  grid-template-rows: minmax(0, 1fr);
}
article {
  width: min(100%, 490px);
  max-height: 100%;
  padding: 26px;
  background: var(--paper);
  overflow: auto;
  border-radius: 23px;
  border: 1px solid var(--line);
  box-shadow: 0 18px 60px #18387522;
  outline: none;
  touch-action: pan-y;
  overscroll-behavior: contain;
}
article *:not(button) {
  touch-action: pan-y;
}
h1,
h3,
p {
  margin: 0;
}
h1 {
  font-size: clamp(23px, 5vw, 28px);
  letter-spacing: -0.04em;
  margin: 5px 0 10px;
}
h3 {
  font-size: 16px;
  margin: 19px 0 5px;
}
p {
  color: var(--muted);
  line-height: 1.5;
  font-size: 14px;
  margin: 13px 0;
}
nav {
  flex-wrap: wrap;
}
nav {
  margin-top: 20px;
  justify-content: flex-end;
}
nav button {
  flex: auto;
}
.primary,
.primary:hover {
  background: var(--accent);
  color: var(--on);
  border-color: transparent;
}
.person,
.code {
  padding: 10px 14px;
  background: var(--soft);
  border-radius: 14px;
  margin: 7px 0;
}
.roster {
  max-height: clamp(110px, 35dvh, 350px);
  overflow-y: auto;
  overscroll-behavior: contain;
  scrollbar-gutter: stable;
  border-radius: 14px;
}
.roster:focus-visible { outline: 2px solid var(--accent); }
.person { padding: 3px 10px; }
.roster .person img { width: 38px; height: 38px; }
.code {
  flex-wrap: wrap;
}
.share {
  display: flex;
  gap: 7px;
  flex-wrap: wrap;
}
.share button,
.qr-time {
  display: inline-flex;
  align-items: center;
  justify-content: center;
  gap: 6px;
  padding: 9px 11px;
}
.qr {
  width: min(100%, 268px);
  margin: 20px auto 14px;
  background: white;
  border-radius: 14px;
  border: 1px solid var(--line);
  overflow: hidden;
}
.qr svg {
  display: block;
  width: 100%;
  shape-rendering: crispEdges;
}
.qr-time {
  display: flex;
  width: fit-content;
  margin: auto;
  background: var(--soft);
  border-radius: 12px;
  color: var(--ink);
}
.qr-time + p {
  text-align: center;
}
.person span,
.share {
  margin-left: auto;
}
@media (max-width: 500px) {
  .share { width: 100%; }
  .share button { flex: 1 0 auto; }
}
.person span {
  font-size: 13px;
  font-weight: 650;
  color: var(--accent);
}
.person strong {
  overflow-wrap: anywhere;
  min-width: 0;
}
code {
  font:
    780 clamp(17px, 5vw, 25px) 'Royale Inter',
    sans-serif;
  letter-spacing: 2px;
  user-select: all;
}
.stat {
  display: grid;
  grid-template-columns: 1fr auto;
  align-items: center;
  gap: 5px;
  font-size: 14px;
  margin: 12px 0;
}
.stat b {
  color: var(--accent);
}
.stat span,
.note {
  font-size: 13px;
  color: var(--muted);
}
.stat span,
.bar {
  grid-column: span 2;
}
.bar {
  height: 6px;
  background: var(--soft);
  border-radius: 6px;
  overflow: hidden;
}
.bar i {
  display: block;
  height: 100%;
  background: var(--accent);
  border-radius: 6px;
}
@media (max-height: 690px) and (min-width: 980px) {
  .mission,
  .probability {
    margin-top: 12px;
  }
  .move,
  .skills {
    margin-bottom: 12px;
  }
  .paper {
    padding: 13px;
  }
  #stick {
    width: 86px;
  }
  .skill {
    min-height: 43px;
    padding-block: 6px;
  }
  #guide {
    margin-top: 9px;
  }
  #steps {
    margin-top: 10px;
  }
  #leaders span {
    display: none;
  }
}
@media (max-width: 979px) and (min-height: 551px), (max-width: 539px) {
  main {
    grid-template-columns: 12px minmax(0, 1fr) 12px;
    grid-template-rows: auto auto auto minmax(0, 1fr) auto;
  }
  .game-name {
    display: none;
  }
  header {
    padding: 9px 12px;
    gap: 8px;
    min-height: 58px;
  }
  .logo {
    font-size: 20px;
    gap: 5px;
  }
  .logo img {
    width: 28px;
    height: 30px;
  }
  #time,
  #alive {
    font-size: 14px;
    min-width: 0;
    gap: 4px;
  }
  #time {
    padding: 8px;
  }
  #alive small {
    display: none;
  }
  header svg {
    width: 18px;
  }
  .square {
    width: 40px;
    min-height: 40px;
  }
  .mission {
    grid-row: 2;
    grid-column: 2;
    margin: 7px 0 0;
    padding: 9px 12px 3px;
    border-radius: 16px 16px 0 0;
    border-bottom: 0;
    box-shadow: none;
  }
  .titles {
    flex-direction: row-reverse;
    justify-content: space-between;
    align-items: center;
  }
  .titles small {
    font-size: 11px;
    letter-spacing: 0.25px;
  }
  .titles strong {
    font-size: 16px;
  }
  #steps,
  .probability h3,
  .lane i {
    display: none;
  }
  #guide {
    margin-top: 4px;
    font-size: 12px;
    line-height: 1.32;
  }
  .probability {
    grid-row: 3;
    grid-column: 2;
    margin: 0;
    padding: 4px 10px 9px;
    border-top: 0;
    border-radius: 0 0 16px 16px;
  }
  #odds {
    display: flex;
    gap: 5px;
  }
  .lane {
    gap: 5px;
    flex: 1;
    font-size: 12px;
    justify-content: center;
    line-height: 1.2;
    padding: 6px 0;
    border-radius: 8px;
  }
  .lane b {
    margin: 0;
    font-size: 15px;
  }
  #odds:has(.lane-2-0) .lane {
    font-size: 11px;
    gap: 3px;
  }
  #odds:has(.lane-2-0) b {
    font-size: 13px;
  }
  #leaders {
    flex-wrap: nowrap;
    font-size: 11px;
    margin-top: 3px;
    padding-top: 0;
    border: 0;
    gap: 7px;
  }
  #leaders svg {
    width: 16px;
    height: 16px;
  }
  #leaders b {
    flex: none;
  }
  #leaders span {
    flex-basis: auto;
    min-width: 0;
  }
  canvas {
    grid-row: 4;
    grid-column: 1/-1;
  }
  footer {
    grid-row: 5;
    grid-column: 1/-1;
    display: flex;
    align-items: center;
    justify-content: space-between;
    padding: 8px 16px 10px;
    gap: 6px;
    background: var(--paper);
    border-top: 1px solid var(--line);
  }
  .move,
  .skills {
    display: flex;
    gap: 7px;
    margin: 0;
    padding: 0;
    border: 0;
    box-shadow: none;
  }
  .skill {
    flex-direction: column;
    min-width: clamp(55px, 18vw, 83px);
    min-height: 63px;
    font-size: 12px;
    justify-content: center;
    padding: 8px 3px;
  }
  .skill kbd,
  .skills h3,
  .keys {
    display: none;
  }
  .skill:disabled kbd,
  .skill.active kbd {
    display: block;
    padding: 0;
    margin: 0;
    border: 0;
    background: transparent;
    color: inherit;
  }
  #stick {
    width: clamp(78px, 22vw, 98px);
  }
}
@media (max-width: 359px) {
  header {
    gap: 4px;
    padding-inline: 7px;
  }
  .logo {
    font-size: 18px;
  }
  #odds:has(.lane-2-0) .lane {
    flex-direction: column;
    gap: 0;
    padding-block: 3px;
  }
  .square {
    width: 36px;
    min-height: 38px;
  }
  footer {
    padding-inline: 10px;
  }
}
@media (max-height: 730px) and (max-width: 979px) {
  .mission {
    margin-top: 5px;
    padding-top: 6px;
  }
  .probability {
    padding-bottom: 6px;
  }
  footer {
    padding-block: 6px;
  }
  #stick {
    width: 76px;
  }
}
@media (max-height: 550px) and (min-width: 540px) {
  main {
    grid-template-columns: 11px 107px minmax(0, 1fr) 108px 11px;
    grid-template-rows: auto minmax(0, 1fr) auto;
  }
  header {
    padding: 3px 12px;
    gap: 8px;
    min-height: 44px;
  }
  .game-name,
  .keys,
  .skills h3,
  #steps,
  .probability h3,
  .lane i {
    display: none;
  }
  .logo {
    font-size: 18px;
    gap: 5px;
  }
  .logo img {
    width: 25px;
    height: 25px;
  }
  .square {
    min-height: 34px;
    width: 36px;
  }
  #time,
  #alive {
    padding: 4px 10px;
    font-size: 14px;
    min-width: 0;
  }
  .paper {
    padding: 7px;
    margin-block: 7px;
    border-radius: 13px;
  }
  .titles {
    gap: 3px;
  }
  .titles strong {
    font-size: 13px;
  }
  .titles small {
    font-size: 9px;
    letter-spacing: 0;
  }
  #guide {
    font-size: 11px;
    line-height: 1.25;
    margin-top: 5px;
  }
  #odds {
    display: grid;
    gap: 3px;
  }
  .lane {
    padding: 3px 5px;
    gap: 2px;
    font-size: 10px;
  }
  .lane b {
    font-size: 12px;
  }
  #leaders {
    font-size: 11px;
  }
  #leaders span {
    display: none;
  }
  #stick {
    width: 73px;
  }
  .skills {
    display: grid;
    gap: 4px;
  }
  .skill {
    padding: 5px;
    min-height: 39px;
    font-size: 11px;
  }
  .skill svg {
    width: 16px;
  }
  .skill kbd {
    display: none;
  }
  .move,
  .skills {
    padding: 0;
    box-shadow: none;
    border: none;
    background: none;
  }
}
@media (max-height: 385px) and (min-width: 540px) {
  .mission,
  .probability {
    margin-top: 4px;
  }
  .move,
  .skills {
    margin-bottom: 4px;
  }
  .skill {
    min-height: 34px;
    padding: 2px 5px;
  }
  #guide {
    line-height: 1.15;
  }
  #leaders {
    margin: 0;
    padding: 0;
    border: none;
  }
}
@media (max-width: 600px) and (orientation: portrait) {
  main {
    grid-template-columns: 7px minmax(0, 1fr) 7px;
  }
  .mission {
    display: flex;
    align-items: center;
    flex-wrap: wrap;
    justify-content: space-between;
    gap: 3px 6px;
    padding: 7px 10px 1px;
    margin: 5px 0 0;
  }
  .titles {
    flex-direction: row;
    gap: 7px;
  }
  .titles small {
    background: var(--tint);
    border-radius: 7px;
    padding: 3px 6px;
    font-size: 11px;
  }
  .titles strong {
    font-size: 15px;
  }
  #guide {
    margin: 0;
    font-size: 11px;
    line-height: 1.1;
    font-weight: 600;
    text-align: right;
  }
  #leaders {
    flex-basis: 100%;
    margin: 0;
  }
  .probability {
    padding: 4px 8px 7px;
  }
  .lane {
    padding-block: 5px;
  }
}

/* Match results */
#shade.results {
  padding: clamp(7px, 2vw, 22px);
  grid-template-columns: minmax(0, 1fr);
  background: #081a45a8;
}
.results article {
  width: min(100%, 902px);
  padding: 0;
  display: flex;
  flex-direction: column;
  overflow: hidden;
  box-shadow: 0 16px 72px #030c305c;
}
.result-body {
  display: grid;
  grid-template-columns: minmax(0, 1.12fr) minmax(0, 1fr);
  min-height: 0;
  overflow: auto;
  overscroll-behavior: contain;
  scrollbar-width: thin;
}
.result-left {
  padding: 16px;
  min-width: 0;
}
.ceremony {
  container-type: inline-size;
  position: relative;
  isolation: isolate;
  border-radius: 17px;
  overflow: hidden;
  color: white;
  background:
    repeating-conic-gradient(from 0deg at 50% 66%, #fff1 0 10deg, transparent 10deg 22.5deg),
    radial-gradient(ellipse at 50% 68%, #68e2ff, #1664e7 47%, #20227d 90%);
}
.ceremony::before, .ceremony::after {
  content: "";
  position: absolute;
  pointer-events: none;
  aspect-ratio: 1;
  width: 1.5cqw;
  border-radius: 12% 55%;
  z-index: -1;
  top: 0;
  background: white;
  box-shadow:
    8cqw 9cqw #ff7e9e, 27cqw 5cqw #5df1ec, 18cqw 30cqw #fed949,
    31cqw 34cqw #9bffff, 12cqw 40cqw #8fbbff, 36cqw 45cqw #ffc966,
    5cqw 51cqw #66ffda, 90cqw 35cqw #ff8ca5, 62cqw 37cqw #fff,
    14cqw 14cqw #fff, 80cqw 6cqw #fff, 85cqw 47cqw #fff;
}
.ceremony::after {
  transform: scaleX(-1);
  right: 0;
  top: 3cqw;
  border-radius: 50%;
  width: 1cqw;
}
.stars {
  display: flex;
  gap: 2cqw;
  height: 14cqw;
  justify-content: center;
  align-items: flex-end;
}
.stars svg {
  width: 8cqw;
  transform: rotate(-15deg);
  filter: drop-shadow(0 1px 4px #ffc33980);
}
.stars svg:nth-child(2) {
  width: 11cqw;
  transform: translateY(-1cqw);
}
.stars svg:last-child {
  transform: rotate(15deg);
}
.ceremony h1 {
  position: relative;
  margin: 1.8cqw auto 0;
  width: 66%;
  text-align: center;
  color: #412000;
  text-shadow: 0 1px #fff8;
  font-size: 5cqw;
  font-weight: 950;
  text-transform: uppercase;
  line-height: 1.12;
  letter-spacing: 0.015em;
  filter: drop-shadow(0 1cqw 0.25cqw #06104452);
}
.ceremony h1 span {
  display: block;
  padding: 1.7cqw 0;
  border: 0.6cqw solid #ffec90;
  border-radius: 1.6cqw;
  background: linear-gradient(165deg,#ffb71c 3%, #fff690 38%, #ffd539 63%, #ffaf0d);
  box-shadow: inset 0 -0.6cqw #f79e16, 0 0.6cqw #be6007;
}
.ceremony h1::before, .ceremony h1::after {
  content: "";
  position: absolute;
  top: 3cqw;
  left: -10cqw;
  height: 100%;
  width: 15cqw;
  z-index: -1;
  background: linear-gradient(40deg, #ed6404, #ffb318 58%, #893507 59%);
  clip-path: polygon(0 0,100% 0,100% 100%,0 100%,25% 50%);
}
.ceremony h1::after {
  right: -10cqw;
  left: auto;
  transform: scaleX(-1);
}
.podium {
  display: grid;
  grid-template-columns: 1fr 1.08fr 1fr;
  align-items: end;
  padding: 7.2cqw 3cqw 0;
  gap: 0.7cqw;
}
.place {
  min-width: 0;
  text-align: center;
  --metal: #d0e6ff;
  --edge: #87a8df;
  --type: #142d53;
  --height: 24cqw;
}
.place-1 {
  grid-column: 2;
  grid-row: 1;
  --metal: #ffea71;
  --edge: #f8a113;
  --type: #492800;
  --height: 31cqw;
}
.place-2 { grid-column: 1; grid-row: 1; }
.place-3 {
  --metal: #ffb27a;
  --edge: #e67541;
  --type: #481a07;
  --height: 21cqw;
}
.runner {
  position: relative;
  z-index: 1;
  margin: 0 auto -1.4cqw;
  width: 20cqw;
}
.runner img {
  display: block;
  width: 100%;
  filter: drop-shadow(0 1cqw 0.5cqw #08217a55);
}
.place-1 .runner { width: 25cqw; }
.runner svg {
  position: absolute;
  top: -3.4cqw;
  left: 50%;
  width: 8cqw;
  height: 8cqw;
  z-index: 1;
  color: #ffef91;
  fill: #ffb714;
  transform: translateX(-50%) rotate(-10deg);
  filter: drop-shadow(0 2px 1px #8e3406);
}
.step {
  position: relative;
  display: flex;
  flex-direction: column;
  align-items: center;
  justify-content: center;
  min-height: var(--height);
  border-radius: 1.7cqw 1.7cqw 0 0;
  border-top: 1.35cqw solid #fffb;
  color: var(--type);
  background:
    linear-gradient(125deg, transparent 30%, #fff3 30% 36%, transparent 36%),
    linear-gradient(var(--metal),var(--edge));
  box-shadow: inset 1cqw 0 #fff3, inset -1cqw 0 #5d2b171c, 0 -1cqw 3cqw #09195333;
}
.step b {
  font-weight: 950;
  font-size: 7cqw;
  line-height: 1;
  text-shadow: 0 0.4cqw #fff6;
}
.place-1 .step b { font-size: 9cqw; }
.step bdi {
  font-weight: 860;
  font-size: 3.85cqw;
  width: 96%;
  line-height: 1.08;
  padding-block: .65cqw;
  overflow-wrap: anywhere;
}
.step bdi.long { font-size: 3.35cqw; }
.score {
  display: inline-flex;
  align-items: center;
  justify-content: center;
  gap: 4px;
  font-weight: 800;
}
.score svg { width: 1.16em; height: 1.16em; fill: #ffc229; stroke: #7f4600; }
.step .score { font-size: 3.6cqw; }
/* Flutter resolves the device preference and the in-app setting together. */
:host(:not([reduce])) .place {
  animation: step-up 520ms cubic-bezier(.18, .9, .25, 1.16) backwards;
}
:host(:not([reduce])) .place-2 { animation-delay: 100ms; }
:host(:not([reduce])) .place-1 { animation-delay: 240ms; }
:host(:not([reduce])) .stars { animation: sparkle 500ms 580ms backwards; }
:host(:not([reduce])) .ceremony h1 { animation: unfurl 450ms backwards; }
@keyframes step-up { from { transform: translateY(100%); } }
@keyframes sparkle {
  from { opacity: 0; transform: scale(.35); }
  65% { transform: scale(1.15); }
}
@keyframes unfurl { from { transform: scaleX(.15); opacity: 0; } }
.personal { margin: 15px 4px 10px; }
.personal div, .board h2 {
  display: flex;
  align-items: center;
  justify-content: space-between;
  letter-spacing: -.03em;
  font-size: 18px;
  gap: 8px;
}
.personal strong { font-weight: 800; }
.personal span { color: var(--accent); font-weight: 850; white-space: nowrap; }
.personal em, .board h2 span {
  font-style: normal;
  font-size: 13px;
  letter-spacing: normal;
  color: var(--muted);
  font-weight: 650;
}
.personal p { margin: 3px 0 0; }
.results details {
  background: var(--soft);
  font-size: 14px;
  border-radius: 13px;
  padding: 0 12px;
}
.results details[open] { padding-bottom: 4px; }
.results summary {
  cursor: pointer;
  padding-block: 12px;
  font-weight: 710;
  color: var(--ink);
}
.results .bar { background: var(--paper); }
.results h3 { margin-top: 3px; }
.board {
  border-left: 1px solid var(--line);
  padding: 0 16px;
  display: flex;
  flex-direction: column;
  min-width: 0;
}
.board h2 {
  margin: 0;
  font-weight: 820;
  padding: 19px 6px 12px;
  background: var(--paper);
  border-bottom: 1px solid var(--line);
  position: sticky;
  top: 0;
  z-index: 2;
}
.board ol {
  padding: 4px 0;
  list-style: none;
  margin: 0;
  scrollbar-width: thin;
  scrollbar-color: var(--muted) transparent;
  overflow: auto;
  flex: 1 1 0;
  min-height: 300px;
}
.board li {
  display: grid;
  align-items: center;
  grid-template-columns: 29px 36px minmax(0, 1fr) auto 48px;
  gap: 6px;
  font-size: 14px;
  padding: 5px 6px;
  border-bottom: 1px solid var(--line);
}
.board li:last-child { border: none; }
.board bdi { font-weight: 700; overflow-wrap: anywhere; }
.board img { width: 36px; }
.board b {
  color: var(--muted);
  text-align: center;
  width: 26px;
  line-height: 26px;
  border-radius: 50%;
}
.board li:nth-child(-n+3) b {
  color: #462709;
  box-shadow: inset 0 -2px #572d122b, inset 0 2px #fff6;
  background: #ffd454;
}
.board li:nth-child(2) b { background: #cddff5; color: #142d53; }
.board li:nth-child(3) b { background: #ffab72; }
.board li[aria-current] {
  background: var(--tint);
  color: var(--accent);
  outline: 2px solid var(--accent);
  outline-offset: -2px;
  border-radius: 11px;
}
.board .tag {
  font-size: 11px;
  color: var(--muted);
  font-weight: 660;
  padding: 2px 6px;
  border-radius: 6px;
  background: var(--soft);
}
.board li[aria-current] .tag { background: var(--accent); color: var(--on); }
.board .tag:empty { padding: 0; }
.board .score { justify-content: flex-end; }
.results nav {
  padding: 13px 16px;
  margin: 0;
  border-top: 1px solid var(--line);
  background: var(--paper);
}
.results nav button {
  display: flex;
  align-items: center;
  justify-content: center;
  gap: 7px;
  flex: 1;
  padding: 11px 5px;
}
.results nav svg { width: 18px; height: 18px; }
@media (max-width: 760px) {
  .results article { max-width: 464px; border-radius: 19px; }
  .result-body { display: block; }
  .result-left { padding: 10px 10px 0; }
  .personal { margin: 10px 4px; }
  .personal div, .board h2 { font-size: 16px; }
  .board { border-left: none; padding: 0 10px; }
  .board h2 { padding: 14px 4px 10px; }
  .board ol { overflow: visible; flex: auto; }
  .board li { padding: 4px; gap: 4px; }
  .results nav { padding: 10px; gap: 7px; }
  .results nav button { font-size: 13px; }
}
@media (max-width: 360px) {
  .results nav svg { display: none; }
  .board li { grid-template-columns: 26px 30px minmax(0,1fr) auto 40px; font-size: 13px; }
  .board img { width: 30px; }
}
@media (max-height: 470px) {
  .results nav { padding-block: 6px; }
  .results article { max-height: 100%; }
}
@media (max-height: 530px) and (min-width: 540px) {
  #shade.results { padding: 6px; }
  .results article { max-width: 892px; height: 100%; }
  .result-body {
    display: grid;
    grid-template-rows: minmax(0, 1fr);
    overflow: hidden;
    flex: 1;
  }
  .result-left { padding: 6px; overflow: auto; scrollbar-width: thin; }
  .ceremony { width: min(100%, max(248px, 112vh - 100px)); margin: auto; }
  .board { padding: 0 8px; border-left: 1px solid var(--line); }
  .board ol { min-height: 0; overflow: auto; flex: 1; }
  .board h2 { padding: 9px 2px; font-size: 15px; }
  .board li { grid-template-columns: 24px 28px minmax(0,1fr) auto 40px; font-size: 13px; }
  .board img { width: 28px; }
}
`;var se=function(f,e){let a=f,s=ue[e],n=null,r=0,o=null,d=[],l={},h=function(p,b){r=a*4+17,n=(function(u){let y=new Array(u);for(let g=0;g<u;g+=1){y[g]=new Array(u);for(let x=0;x<u;x+=1)y[g][x]=null}return y})(r),c(0,0),c(r-7,0),c(0,r-7),v(),k(),P(p,b),a>=7&&w(p),o==null&&(o=F(a,s,d)),T(o,b)},c=function(p,b){for(let u=-1;u<=7;u+=1)if(!(p+u<=-1||r<=p+u))for(let y=-1;y<=7;y+=1)b+y<=-1||r<=b+y||(0<=u&&u<=6&&(y==0||y==6)||0<=y&&y<=6&&(u==0||u==6)||2<=u&&u<=4&&2<=y&&y<=4?n[p+u][b+y]=!0:n[p+u][b+y]=!1)},m=function(){let p=0,b=0;for(let u=0;u<8;u+=1){h(!0,u);let y=Q.getLostPoint(l);(u==0||p>y)&&(p=y,b=u)}return b},k=function(){for(let p=8;p<r-8;p+=1)n[p][6]==null&&(n[p][6]=p%2==0);for(let p=8;p<r-8;p+=1)n[6][p]==null&&(n[6][p]=p%2==0)},v=function(){let p=Q.getPatternPosition(a);for(let b=0;b<p.length;b+=1)for(let u=0;u<p.length;u+=1){let y=p[b],g=p[u];if(n[y][g]==null)for(let x=-2;x<=2;x+=1)for(let M=-2;M<=2;M+=1)x==-2||x==2||M==-2||M==2||x==0&&M==0?n[y+x][g+M]=!0:n[y+x][g+M]=!1}},w=function(p){let b=Q.getBCHTypeNumber(a);for(let u=0;u<18;u+=1){let y=!p&&(b>>u&1)==1;n[Math.floor(u/3)][u%3+r-8-3]=y}for(let u=0;u<18;u+=1){let y=!p&&(b>>u&1)==1;n[u%3+r-8-3][Math.floor(u/3)]=y}},P=function(p,b){let u=s<<3|b,y=Q.getBCHTypeInfo(u);for(let g=0;g<15;g+=1){let x=!p&&(y>>g&1)==1;g<6?n[g][8]=x:g<8?n[g+1][8]=x:n[r-15+g][8]=x}for(let g=0;g<15;g+=1){let x=!p&&(y>>g&1)==1;g<8?n[8][r-g-1]=x:g<9?n[8][15-g-1+1]=x:n[8][15-g-1]=x}n[r-8][8]=!p},T=function(p,b){let u=-1,y=r-1,g=7,x=0,M=Q.getMaskFunction(b);for(let R=r-1;R>0;R-=2)for(R==6&&(R-=1);;){for(let C=0;C<2;C+=1)if(n[y][R-C]==null){let D=!1;x<p.length&&(D=(p[x]>>>g&1)==1),M(y,R-C)&&(D=!D),n[y][R-C]=D,g-=1,g==-1&&(x+=1,g=7)}if(y+=u,y<0||r<=y){y-=u,u=-u;break}}},U=function(p,b){let u=0,y=0,g=0,x=new Array(b.length),M=new Array(b.length);for(let A=0;A<b.length;A+=1){let E=b[A].dataCount,z=b[A].totalCount-E;y=Math.max(y,E),g=Math.max(g,z),x[A]=new Array(E);for(let W=0;W<x[A].length;W+=1)x[A][W]=255&p.getBuffer()[W+u];u+=E;let De=Q.getErrorCorrectPolynomial(z),Ue=pe(x[A],De.getLength()-1).mod(De);M[A]=new Array(De.getLength()-1);for(let W=0;W<M[A].length;W+=1){let Fe=W+Ue.getLength()-M[A].length;M[A][W]=Fe>=0?Ue.getAt(Fe):0}}let R=0;for(let A=0;A<b.length;A+=1)R+=b[A].totalCount;let C=new Array(R),D=0;for(let A=0;A<y;A+=1)for(let E=0;E<b.length;E+=1)A<x[E].length&&(C[D]=x[E][A],D+=1);for(let A=0;A<g;A+=1)for(let E=0;E<b.length;E+=1)A<M[E].length&&(C[D]=M[E][A],D+=1);return C},F=function(p,b,u){let y=Ze.getRSBlocks(p,b),g=Xe();for(let M=0;M<u.length;M+=1){let R=u[M];g.put(R.getMode(),4),g.put(R.getLength(),Q.getLengthInBits(R.getMode(),p)),R.write(g)}let x=0;for(let M=0;M<y.length;M+=1)x+=y[M].dataCount;if(g.getLengthInBits()>x*8)throw"code length overflow. ("+g.getLengthInBits()+">"+x*8+")";for(g.getLengthInBits()+4<=x*8&&g.put(0,4);g.getLengthInBits()%8!=0;)g.putBit(!1);for(;!(g.getLengthInBits()>=x*8||(g.put(236,8),g.getLengthInBits()>=x*8));)g.put(17,8);return U(g,y)};l.addData=function(p,b){b=b||"Byte";let u=null;switch(b){case"Numeric":u=ut(p);break;case"Alphanumeric":u=pt(p);break;case"Byte":u=mt(p);break;case"Kanji":u=gt(p);break;default:throw"mode:"+b}d.push(u),o=null},l.isDark=function(p,b){if(p<0||r<=p||b<0||r<=b)throw p+","+b;return n[p][b]},l.getModuleCount=function(){return r},l.make=function(){if(a<1){let p=1;for(;p<40;p++){let b=Ze.getRSBlocks(p,s),u=Xe();for(let g=0;g<d.length;g++){let x=d[g];u.put(x.getMode(),4),u.put(x.getLength(),Q.getLengthInBits(x.getMode(),p)),x.write(u)}let y=0;for(let g=0;g<b.length;g++)y+=b[g].dataCount;if(u.getLengthInBits()<=y*8)break}a=p}h(!1,m())},l.createTableTag=function(p,b){p=p||2,b=typeof b>"u"?p*4:b;let u="";u+='<table style="',u+=" border-width: 0px; border-style: none;",u+=" border-collapse: collapse;",u+=" padding: 0px; margin: "+b+"px;",u+='">',u+="<tbody>";for(let y=0;y<l.getModuleCount();y+=1){u+="<tr>";for(let g=0;g<l.getModuleCount();g+=1)u+='<td style="',u+=" border-width: 0px; border-style: none;",u+=" border-collapse: collapse;",u+=" padding: 0px; margin: 0px;",u+=" width: "+p+"px;",u+=" height: "+p+"px;",u+=" background-color: ",u+=l.isDark(y,g)?"#000000":"#ffffff",u+=";",u+='"/>';u+="</tr>"}return u+="</tbody>",u+="</table>",u},l.createSvgTag=function(p,b,u,y){let g={};typeof arguments[0]=="object"&&(g=arguments[0],p=g.cellSize,b=g.margin,u=g.alt,y=g.title),p=p||2,b=typeof b>"u"?p*4:b,u=typeof u=="string"?{text:u}:u||{},u.text=u.text||null,u.id=u.text?u.id||"qrcode-description":null,y=typeof y=="string"?{text:y}:y||{},y.text=y.text||null,y.id=y.text?y.id||"qrcode-title":null;let x=l.getModuleCount()*p+b*2,M,R,C,D,A="",E;for(E="l"+p+",0 0,"+p+" -"+p+",0 0,-"+p+"z ",A+='<svg version="1.1" xmlns="http://www.w3.org/2000/svg"',A+=g.scalable?"":' width="'+x+'px" height="'+x+'px"',A+=' viewBox="0 0 '+x+" "+x+'" ',A+=' preserveAspectRatio="xMinYMin meet"',A+=y.text||u.text?' role="img" aria-labelledby="'+B([y.id,u.id].join(" ").trim())+'"':"",A+=">",A+=y.text?'<title id="'+B(y.id)+'">'+B(y.text)+"</title>":"",A+=u.text?'<description id="'+B(u.id)+'">'+B(u.text)+"</description>":"",A+='<rect width="100%" height="100%" fill="white" cx="0" cy="0"/>',A+='<path d="',C=0;C<l.getModuleCount();C+=1)for(D=C*p+b,M=0;M<l.getModuleCount();M+=1)l.isDark(C,M)&&(R=M*p+b,A+="M"+R+","+D+E);return A+='" stroke="transparent" fill="black"/>',A+="</svg>",A},l.createDataURL=function(p,b){p=p||2,b=typeof b>"u"?p*4:b;let u=l.getModuleCount()*p+b*2,y=b,g=u-b;return wt(u,u,function(x,M){if(y<=x&&x<g&&y<=M&&M<g){let R=Math.floor((x-y)/p),C=Math.floor((M-y)/p);return l.isDark(C,R)?0:1}else return 1})},l.createImgTag=function(p,b,u){p=p||2,b=typeof b>"u"?p*4:b;let y=l.getModuleCount()*p+b*2,g="";return g+="<img",g+=' src="',g+=l.createDataURL(p,b),g+='"',g+=' width="',g+=y,g+='"',g+=' height="',g+=y,g+='"',u&&(g+=' alt="',g+=B(u),g+='"'),g+="/>",g};let B=function(p){let b="";for(let u=0;u<p.length;u+=1){let y=p.charAt(u);switch(y){case"<":b+="&lt;";break;case">":b+="&gt;";break;case"&":b+="&amp;";break;case'"':b+="&quot;";break;default:b+=y;break}}return b},$=function(p){p=typeof p>"u"?2:p;let u=l.getModuleCount()*1+p*2,y=p,g=u-p,x,M,R,C,D,A={"\u2588\u2588":"\u2588","\u2588 ":"\u2580"," \u2588":"\u2584","  ":" "},E={"\u2588\u2588":"\u2580","\u2588 ":"\u2580"," \u2588":" ","  ":" "},z="";for(x=0;x<u;x+=2){for(R=Math.floor((x-y)/1),C=Math.floor((x+1-y)/1),M=0;M<u;M+=1)D="\u2588",y<=M&&M<g&&y<=x&&x<g&&l.isDark(R,Math.floor((M-y)/1))&&(D=" "),y<=M&&M<g&&y<=x+1&&x+1<g&&l.isDark(C,Math.floor((M-y)/1))?D+=" ":D+="\u2588",z+=p<1&&x+1>=g?E[D]:A[D];z+=`
`}return u%2&&p>0?z.substring(0,z.length-u-1)+Array(u+1).join("\u2580"):z.substring(0,z.length-1)};return l.createASCII=function(p,b){if(p=p||1,p<2)return $(b);p-=1,b=typeof b>"u"?p*2:b;let u=l.getModuleCount()*p+b*2,y=b,g=u-b,x,M,R,C,D=Array(p+1).join("\u2588\u2588"),A=Array(p+1).join("  "),E="",z="";for(x=0;x<u;x+=1){for(R=Math.floor((x-y)/p),z="",M=0;M<u;M+=1)C=1,y<=M&&M<g&&y<=x&&x<g&&l.isDark(R,Math.floor((M-y)/p))&&(C=0),z+=C?D:A;for(R=0;R<p;R+=1)E+=z+`
`}return E.substring(0,E.length-1)},l.renderTo2dContext=function(p,b){b=b||2;let u=l.getModuleCount();for(let y=0;y<u;y++)for(let g=0;g<u;g++)p.fillStyle=l.isDark(y,g)?"black":"white",p.fillRect(g*b,y*b,b,b)},l};se.stringToBytes=function(f){let e=[];for(let i=0;i<f.length;i+=1){let t=f.charCodeAt(i);e.push(t&255)}return e};se.createStringToBytes=function(f,e){let i=(function(){let a=yt(f),s=function(){let o=a.read();if(o==-1)throw"eof";return o},n=0,r={};for(;;){let o=a.read();if(o==-1)break;let d=s(),l=s(),h=s(),c=String.fromCharCode(o<<8|d),m=l<<8|h;r[c]=m,n+=1}if(n!=e)throw n+" != "+e;return r})(),t=63;return function(a){let s=[];for(let n=0;n<a.length;n+=1){let r=a.charCodeAt(n);if(r<128)s.push(r);else{let o=i[a.charAt(n)];typeof o=="number"?(o&255)==o?s.push(o):(s.push(o>>>8),s.push(o&255)):s.push(t)}}return s}};var N={MODE_NUMBER:1,MODE_ALPHA_NUM:2,MODE_8BIT_BYTE:4,MODE_KANJI:8},ue={L:1,M:0,Q:3,H:2},J={PATTERN000:0,PATTERN001:1,PATTERN010:2,PATTERN011:3,PATTERN100:4,PATTERN101:5,PATTERN110:6,PATTERN111:7},Q=(function(){let f=[[],[6,18],[6,22],[6,26],[6,30],[6,34],[6,22,38],[6,24,42],[6,26,46],[6,28,50],[6,30,54],[6,32,58],[6,34,62],[6,26,46,66],[6,26,48,70],[6,26,50,74],[6,30,54,78],[6,30,56,82],[6,30,58,86],[6,34,62,90],[6,28,50,72,94],[6,26,50,74,98],[6,30,54,78,102],[6,28,54,80,106],[6,32,58,84,110],[6,30,58,86,114],[6,34,62,90,118],[6,26,50,74,98,122],[6,30,54,78,102,126],[6,26,52,78,104,130],[6,30,56,82,108,134],[6,34,60,86,112,138],[6,30,58,86,114,142],[6,34,62,90,118,146],[6,30,54,78,102,126,150],[6,24,50,76,102,128,154],[6,28,54,80,106,132,158],[6,32,58,84,110,136,162],[6,26,54,82,110,138,166],[6,30,58,86,114,142,170]],e=1335,i=7973,t=21522,a={},s=function(n){let r=0;for(;n!=0;)r+=1,n>>>=1;return r};return a.getBCHTypeInfo=function(n){let r=n<<10;for(;s(r)-s(e)>=0;)r^=e<<s(r)-s(e);return(n<<10|r)^t},a.getBCHTypeNumber=function(n){let r=n<<12;for(;s(r)-s(i)>=0;)r^=i<<s(r)-s(i);return n<<12|r},a.getPatternPosition=function(n){return f[n-1]},a.getMaskFunction=function(n){switch(n){case J.PATTERN000:return function(r,o){return(r+o)%2==0};case J.PATTERN001:return function(r,o){return r%2==0};case J.PATTERN010:return function(r,o){return o%3==0};case J.PATTERN011:return function(r,o){return(r+o)%3==0};case J.PATTERN100:return function(r,o){return(Math.floor(r/2)+Math.floor(o/3))%2==0};case J.PATTERN101:return function(r,o){return r*o%2+r*o%3==0};case J.PATTERN110:return function(r,o){return(r*o%2+r*o%3)%2==0};case J.PATTERN111:return function(r,o){return(r*o%3+(r+o)%2)%2==0};default:throw"bad maskPattern:"+n}},a.getErrorCorrectPolynomial=function(n){let r=pe([1],0);for(let o=0;o<n;o+=1)r=r.multiply(pe([1,V.gexp(o)],0));return r},a.getLengthInBits=function(n,r){if(1<=r&&r<10)switch(n){case N.MODE_NUMBER:return 10;case N.MODE_ALPHA_NUM:return 9;case N.MODE_8BIT_BYTE:return 8;case N.MODE_KANJI:return 8;default:throw"mode:"+n}else if(r<27)switch(n){case N.MODE_NUMBER:return 12;case N.MODE_ALPHA_NUM:return 11;case N.MODE_8BIT_BYTE:return 16;case N.MODE_KANJI:return 10;default:throw"mode:"+n}else if(r<41)switch(n){case N.MODE_NUMBER:return 14;case N.MODE_ALPHA_NUM:return 13;case N.MODE_8BIT_BYTE:return 16;case N.MODE_KANJI:return 12;default:throw"mode:"+n}else throw"type:"+r},a.getLostPoint=function(n){let r=n.getModuleCount(),o=0;for(let h=0;h<r;h+=1)for(let c=0;c<r;c+=1){let m=0,k=n.isDark(h,c);for(let v=-1;v<=1;v+=1)if(!(h+v<0||r<=h+v))for(let w=-1;w<=1;w+=1)c+w<0||r<=c+w||v==0&&w==0||k==n.isDark(h+v,c+w)&&(m+=1);m>5&&(o+=3+m-5)}for(let h=0;h<r-1;h+=1)for(let c=0;c<r-1;c+=1){let m=0;n.isDark(h,c)&&(m+=1),n.isDark(h+1,c)&&(m+=1),n.isDark(h,c+1)&&(m+=1),n.isDark(h+1,c+1)&&(m+=1),(m==0||m==4)&&(o+=3)}for(let h=0;h<r;h+=1)for(let c=0;c<r-6;c+=1)n.isDark(h,c)&&!n.isDark(h,c+1)&&n.isDark(h,c+2)&&n.isDark(h,c+3)&&n.isDark(h,c+4)&&!n.isDark(h,c+5)&&n.isDark(h,c+6)&&(o+=40);for(let h=0;h<r;h+=1)for(let c=0;c<r-6;c+=1)n.isDark(c,h)&&!n.isDark(c+1,h)&&n.isDark(c+2,h)&&n.isDark(c+3,h)&&n.isDark(c+4,h)&&!n.isDark(c+5,h)&&n.isDark(c+6,h)&&(o+=40);let d=0;for(let h=0;h<r;h+=1)for(let c=0;c<r;c+=1)n.isDark(c,h)&&(d+=1);let l=Math.abs(100*d/r/r-50)/5;return o+=l*10,o},a})(),V=(function(){let f=new Array(256),e=new Array(256);for(let t=0;t<8;t+=1)f[t]=1<<t;for(let t=8;t<256;t+=1)f[t]=f[t-4]^f[t-5]^f[t-6]^f[t-8];for(let t=0;t<255;t+=1)e[f[t]]=t;let i={};return i.glog=function(t){if(t<1)throw"glog("+t+")";return e[t]},i.gexp=function(t){for(;t<0;)t+=255;for(;t>=256;)t-=255;return f[t]},i})(),pe=function(f,e){if(typeof f.length>"u")throw f.length+"/"+e;let i=(function(){let a=0;for(;a<f.length&&f[a]==0;)a+=1;let s=new Array(f.length-a+e);for(let n=0;n<f.length-a;n+=1)s[n]=f[n+a];return s})(),t={};return t.getAt=function(a){return i[a]},t.getLength=function(){return i.length},t.multiply=function(a){let s=new Array(t.getLength()+a.getLength()-1);for(let n=0;n<t.getLength();n+=1)for(let r=0;r<a.getLength();r+=1)s[n+r]^=V.gexp(V.glog(t.getAt(n))+V.glog(a.getAt(r)));return pe(s,0)},t.mod=function(a){if(t.getLength()-a.getLength()<0)return t;let s=V.glog(t.getAt(0))-V.glog(a.getAt(0)),n=new Array(t.getLength());for(let r=0;r<t.getLength();r+=1)n[r]=t.getAt(r);for(let r=0;r<a.getLength();r+=1)n[r]^=V.gexp(V.glog(a.getAt(r))+s);return pe(n,0).mod(a)},t},Ze=(function(){let f=[[1,26,19],[1,26,16],[1,26,13],[1,26,9],[1,44,34],[1,44,28],[1,44,22],[1,44,16],[1,70,55],[1,70,44],[2,35,17],[2,35,13],[1,100,80],[2,50,32],[2,50,24],[4,25,9],[1,134,108],[2,67,43],[2,33,15,2,34,16],[2,33,11,2,34,12],[2,86,68],[4,43,27],[4,43,19],[4,43,15],[2,98,78],[4,49,31],[2,32,14,4,33,15],[4,39,13,1,40,14],[2,121,97],[2,60,38,2,61,39],[4,40,18,2,41,19],[4,40,14,2,41,15],[2,146,116],[3,58,36,2,59,37],[4,36,16,4,37,17],[4,36,12,4,37,13],[2,86,68,2,87,69],[4,69,43,1,70,44],[6,43,19,2,44,20],[6,43,15,2,44,16],[4,101,81],[1,80,50,4,81,51],[4,50,22,4,51,23],[3,36,12,8,37,13],[2,116,92,2,117,93],[6,58,36,2,59,37],[4,46,20,6,47,21],[7,42,14,4,43,15],[4,133,107],[8,59,37,1,60,38],[8,44,20,4,45,21],[12,33,11,4,34,12],[3,145,115,1,146,116],[4,64,40,5,65,41],[11,36,16,5,37,17],[11,36,12,5,37,13],[5,109,87,1,110,88],[5,65,41,5,66,42],[5,54,24,7,55,25],[11,36,12,7,37,13],[5,122,98,1,123,99],[7,73,45,3,74,46],[15,43,19,2,44,20],[3,45,15,13,46,16],[1,135,107,5,136,108],[10,74,46,1,75,47],[1,50,22,15,51,23],[2,42,14,17,43,15],[5,150,120,1,151,121],[9,69,43,4,70,44],[17,50,22,1,51,23],[2,42,14,19,43,15],[3,141,113,4,142,114],[3,70,44,11,71,45],[17,47,21,4,48,22],[9,39,13,16,40,14],[3,135,107,5,136,108],[3,67,41,13,68,42],[15,54,24,5,55,25],[15,43,15,10,44,16],[4,144,116,4,145,117],[17,68,42],[17,50,22,6,51,23],[19,46,16,6,47,17],[2,139,111,7,140,112],[17,74,46],[7,54,24,16,55,25],[34,37,13],[4,151,121,5,152,122],[4,75,47,14,76,48],[11,54,24,14,55,25],[16,45,15,14,46,16],[6,147,117,4,148,118],[6,73,45,14,74,46],[11,54,24,16,55,25],[30,46,16,2,47,17],[8,132,106,4,133,107],[8,75,47,13,76,48],[7,54,24,22,55,25],[22,45,15,13,46,16],[10,142,114,2,143,115],[19,74,46,4,75,47],[28,50,22,6,51,23],[33,46,16,4,47,17],[8,152,122,4,153,123],[22,73,45,3,74,46],[8,53,23,26,54,24],[12,45,15,28,46,16],[3,147,117,10,148,118],[3,73,45,23,74,46],[4,54,24,31,55,25],[11,45,15,31,46,16],[7,146,116,7,147,117],[21,73,45,7,74,46],[1,53,23,37,54,24],[19,45,15,26,46,16],[5,145,115,10,146,116],[19,75,47,10,76,48],[15,54,24,25,55,25],[23,45,15,25,46,16],[13,145,115,3,146,116],[2,74,46,29,75,47],[42,54,24,1,55,25],[23,45,15,28,46,16],[17,145,115],[10,74,46,23,75,47],[10,54,24,35,55,25],[19,45,15,35,46,16],[17,145,115,1,146,116],[14,74,46,21,75,47],[29,54,24,19,55,25],[11,45,15,46,46,16],[13,145,115,6,146,116],[14,74,46,23,75,47],[44,54,24,7,55,25],[59,46,16,1,47,17],[12,151,121,7,152,122],[12,75,47,26,76,48],[39,54,24,14,55,25],[22,45,15,41,46,16],[6,151,121,14,152,122],[6,75,47,34,76,48],[46,54,24,10,55,25],[2,45,15,64,46,16],[17,152,122,4,153,123],[29,74,46,14,75,47],[49,54,24,10,55,25],[24,45,15,46,46,16],[4,152,122,18,153,123],[13,74,46,32,75,47],[48,54,24,14,55,25],[42,45,15,32,46,16],[20,147,117,4,148,118],[40,75,47,7,76,48],[43,54,24,22,55,25],[10,45,15,67,46,16],[19,148,118,6,149,119],[18,75,47,31,76,48],[34,54,24,34,55,25],[20,45,15,61,46,16]],e=function(a,s){let n={};return n.totalCount=a,n.dataCount=s,n},i={},t=function(a,s){switch(s){case ue.L:return f[(a-1)*4+0];case ue.M:return f[(a-1)*4+1];case ue.Q:return f[(a-1)*4+2];case ue.H:return f[(a-1)*4+3];default:return}};return i.getRSBlocks=function(a,s){let n=t(a,s);if(typeof n>"u")throw"bad rs block @ typeNumber:"+a+"/errorCorrectionLevel:"+s;let r=n.length/3,o=[];for(let d=0;d<r;d+=1){let l=n[d*3+0],h=n[d*3+1],c=n[d*3+2];for(let m=0;m<l;m+=1)o.push(e(h,c))}return o},i})(),Xe=function(){let f=[],e=0,i={};return i.getBuffer=function(){return f},i.getAt=function(t){let a=Math.floor(t/8);return(f[a]>>>7-t%8&1)==1},i.put=function(t,a){for(let s=0;s<a;s+=1)i.putBit((t>>>a-s-1&1)==1)},i.getLengthInBits=function(){return e},i.putBit=function(t){let a=Math.floor(e/8);f.length<=a&&f.push(0),t&&(f[a]|=128>>>e%8),e+=1},i},ut=function(f){let e=N.MODE_NUMBER,i=f,t={};t.getMode=function(){return e},t.getLength=function(n){return i.length},t.write=function(n){let r=i,o=0;for(;o+2<r.length;)n.put(a(r.substring(o,o+3)),10),o+=3;o<r.length&&(r.length-o==1?n.put(a(r.substring(o,o+1)),4):r.length-o==2&&n.put(a(r.substring(o,o+2)),7))};let a=function(n){let r=0;for(let o=0;o<n.length;o+=1)r=r*10+s(n.charAt(o));return r},s=function(n){if("0"<=n&&n<="9")return n.charCodeAt(0)-48;throw"illegal char :"+n};return t},pt=function(f){let e=N.MODE_ALPHA_NUM,i=f,t={};t.getMode=function(){return e},t.getLength=function(s){return i.length},t.write=function(s){let n=i,r=0;for(;r+1<n.length;)s.put(a(n.charAt(r))*45+a(n.charAt(r+1)),11),r+=2;r<n.length&&s.put(a(n.charAt(r)),6)};let a=function(s){if("0"<=s&&s<="9")return s.charCodeAt(0)-48;if("A"<=s&&s<="Z")return s.charCodeAt(0)-65+10;switch(s){case" ":return 36;case"$":return 37;case"%":return 38;case"*":return 39;case"+":return 40;case"-":return 41;case".":return 42;case"/":return 43;case":":return 44;default:throw"illegal char :"+s}};return t},mt=function(f){let e=N.MODE_8BIT_BYTE,i=f,t=se.stringToBytes(f),a={};return a.getMode=function(){return e},a.getLength=function(s){return t.length},a.write=function(s){for(let n=0;n<t.length;n+=1)s.put(t[n],8)},a},gt=function(f){let e=N.MODE_KANJI,i=f,t=se.stringToBytes;(function(n,r){let o=t(n);if(o.length!=2||(o[0]<<8|o[1])!=r)throw"sjis not supported."})("\u53CB",38726);let a=t(f),s={};return s.getMode=function(){return e},s.getLength=function(n){return~~(a.length/2)},s.write=function(n){let r=a,o=0;for(;o+1<r.length;){let d=(255&r[o])<<8|255&r[o+1];if(33088<=d&&d<=40956)d-=33088;else if(57408<=d&&d<=60351)d-=49472;else throw"illegal char at "+(o+1)+"/"+d;d=(d>>>8&255)*192+(d&255),n.put(d,13),o+=2}if(o<r.length)throw"illegal char at "+(o+1)},s},Je=function(){let f=[],e={};return e.writeByte=function(i){f.push(i&255)},e.writeShort=function(i){e.writeByte(i),e.writeByte(i>>>8)},e.writeBytes=function(i,t,a){t=t||0,a=a||i.length;for(let s=0;s<a;s+=1)e.writeByte(i[s+t])},e.writeString=function(i){for(let t=0;t<i.length;t+=1)e.writeByte(i.charCodeAt(t))},e.toByteArray=function(){return f},e.toString=function(){let i="";i+="[";for(let t=0;t<f.length;t+=1)t>0&&(i+=","),i+=f[t];return i+="]",i},e},bt=function(){let f=0,e=0,i=0,t="",a={},s=function(r){t+=String.fromCharCode(n(r&63))},n=function(r){if(r<0)throw"n:"+r;if(r<26)return 65+r;if(r<52)return 97+(r-26);if(r<62)return 48+(r-52);if(r==62)return 43;if(r==63)return 47;throw"n:"+r};return a.writeByte=function(r){for(f=f<<8|r&255,e+=8,i+=1;e>=6;)s(f>>>e-6),e-=6},a.flush=function(){if(e>0&&(s(f<<6-e),f=0,e=0),i%3!=0){let r=3-i%3;for(let o=0;o<r;o+=1)t+="="}},a.toString=function(){return t},a},yt=function(f){let e=f,i=0,t=0,a=0,s={};s.read=function(){for(;a<8;){if(i>=e.length){if(a==0)return-1;throw"unexpected end of file./"+a}let o=e.charAt(i);if(i+=1,o=="=")return a=0,-1;if(o.match(/^\s$/))continue;t=t<<6|n(o.charCodeAt(0)),a+=6}let r=t>>>a-8&255;return a-=8,r};let n=function(r){if(65<=r&&r<=90)return r-65;if(97<=r&&r<=122)return r-97+26;if(48<=r&&r<=57)return r-48+52;if(r==43)return 62;if(r==47)return 63;throw"c:"+r};return s},vt=function(f,e){let i=f,t=e,a=new Array(f*e),s={};s.setPixel=function(d,l,h){a[l*i+d]=h},s.write=function(d){d.writeString("GIF87a"),d.writeShort(i),d.writeShort(t),d.writeByte(128),d.writeByte(0),d.writeByte(0),d.writeByte(0),d.writeByte(0),d.writeByte(0),d.writeByte(255),d.writeByte(255),d.writeByte(255),d.writeString(","),d.writeShort(0),d.writeShort(0),d.writeShort(i),d.writeShort(t),d.writeByte(0);let l=2,h=r(l);d.writeByte(l);let c=0;for(;h.length-c>255;)d.writeByte(255),d.writeBytes(h,c,255),c+=255;d.writeByte(h.length-c),d.writeBytes(h,c,h.length-c),d.writeByte(0),d.writeString(";")};let n=function(d){let l=d,h=0,c=0,m={};return m.write=function(k,v){if(k>>>v)throw"length over";for(;h+v>=8;)l.writeByte(255&(k<<h|c)),v-=8-h,k>>>=8-h,c=0,h=0;c=k<<h|c,h=h+v},m.flush=function(){h>0&&l.writeByte(c)},m},r=function(d){let l=1<<d,h=(1<<d)+1,c=d+1,m=o();for(let T=0;T<l;T+=1)m.add(String.fromCharCode(T));m.add(String.fromCharCode(l)),m.add(String.fromCharCode(h));let k=Je(),v=n(k);v.write(l,c);let w=0,P=String.fromCharCode(a[w]);for(w+=1;w<a.length;){let T=String.fromCharCode(a[w]);w+=1,m.contains(P+T)?P=P+T:(v.write(m.indexOf(P),c),m.size()<4095&&(m.size()==1<<c&&(c+=1),m.add(P+T)),P=T)}return v.write(m.indexOf(P),c),v.write(h,c),v.flush(),k.toByteArray()},o=function(){let d={},l=0,h={};return h.add=function(c){if(h.contains(c))throw"dup key:"+c;d[c]=l,l+=1},h.size=function(){return l},h.indexOf=function(c){return d[c]},h.contains=function(c){return typeof d[c]<"u"},h};return s},wt=function(f,e,i){let t=vt(f,e);for(let r=0;r<e;r+=1)for(let o=0;o<f;o+=1)t.setPixel(o,r,i(o,r));let a=Je();t.write(a);let s=bt(),n=a.toByteArray();for(let r=0;r<n.length;r+=1)s.writeByte(n[r]);return s.flush(),"data:image/gif;base64,"+s},Qe=se,qt=se.stringToBytes;var I=20,Ve=typeof Intl.Segmenter=="function"?new Intl.Segmenter(void 0,{granularity:"grapheme"}):null;function ne(f){let e=f.replace(/[\u0000-\u001f\u202a-\u202e\u2066-\u2069]/g,"").trim();return(Ve?Array.from(Ve.segment(e),i=>i.segment):Array.from(e)).slice(0,10).join("")}var et={1:{title:"PUSINGAN 1: JAMBATAN BOM",subtitle:"Kebarangkalian Teori"},2:{title:"PUSINGAN 2: ZON LASER",subtitle:"Peristiwa Pelengkap"},3:{title:"PUSINGAN 3: MESIN GACHA ROYALE",subtitle:"Kebarangkalian Eksperimen"}},G=[{id:"kuning-cyber",name:"Kuning Kilat",hoodie:"#facc15",hoodieDark:"#ca8a04",accent:"#22d3ee",backpack:"#0ea5e9",headwear:"cap",headwearColor:"#facc15",skin:"#f6c79c"},{id:"sian-neon",name:"Sian Neon",hoodie:"#06b6d4",hoodieDark:"#0e7490",accent:"#fde047",backpack:"#ec4899",headwear:"headphones",headwearColor:"#38bdf8",skin:"#f2be92"},{id:"merah-jambu",name:"Magenta Pop",hoodie:"#ec4899",hoodieDark:"#be185d",accent:"#67e8f9",backpack:"#a855f7",headwear:"beanie",headwearColor:"#f472b6",skin:"#f8cfb0"},{id:"ungu-galaksi",name:"Ungu Galaksi",hoodie:"#8b5cf6",hoodieDark:"#5b21b6",accent:"#facc15",backpack:"#22d3ee",headwear:"visor",headwearColor:"#c084fc",skin:"#e7b185"},{id:"hijau-turbo",name:"Hijau Turbo",hoodie:"#10b981",hoodieDark:"#047857",accent:"#fef08a",backpack:"#f97316",headwear:"beanie",headwearColor:"#34d399",skin:"#f1c197"},{id:"oren-api",name:"Oren Api",hoodie:"#f97316",hoodieDark:"#c2410c",accent:"#38bdf8",backpack:"#facc15",headwear:"cap",headwearColor:"#ef4444",skin:"#e5aa7c"},{id:"biru-royale",name:"Biru Royale",hoodie:"#3b82f6",hoodieDark:"#1d4ed8",accent:"#f472b6",backpack:"#facc15",headwear:"headphones",headwearColor:"#60a5fa",skin:"#f4c69e"},{id:"merah-juara",name:"Merah Juara",hoodie:"#ef4444",hoodieDark:"#b91c1c",accent:"#fde047",backpack:"#38bdf8",headwear:"cap",headwearColor:"#ffffff",skin:"#ebb88e"},{id:"kucing-malam",name:"Kucing Malam",hoodie:"#7465d8",hoodieDark:"#39306d",accent:"#55f5df",backpack:"#e48cfa",headwear:"cat",headwearColor:"#343052",skin:"#efb48d"},{id:"arnab-salji",name:"Arnab Salji",hoodie:"#f1f9ff",hoodieDark:"#84c8f7",accent:"#ff87ab",backpack:"#ba94ff",headwear:"bunny",headwearColor:"#f9fcff",skin:"#cc885e"},{id:"beruang-madu",name:"Beruang Madu",hoodie:"#ffa52e",hoodieDark:"#d2650f",accent:"#ffec95",backpack:"#dc5064",headwear:"bear",headwearColor:"#c87a3e",skin:"#fbd2a7"},{id:"dino-limau",name:"Dino Limau",hoodie:"#a5e635",hoodieDark:"#39a531",accent:"#ff932d",backpack:"#009e89",headwear:"dino",headwearColor:"#9ce543",skin:"#e9ac79"}],xe=["Aiman","Nurul","Danish","Aina","Haziq","Siti","Faris","Izzati","Amirul","Batrisyia","Zikri","Qistina","Hakim","Sofia","Nabil","Damia","Syafiq","Aleeya","Rayyan"],L=1240,Te=820,Be=715,me=185,_=638,q=262,Me=224,Le=70,re=3,ee=140,oe=1100,j=160,le=735,Z=14,X=135,he=1105,ge=165,Ne=745,_e=245,He=590,de=.22,ie=2.4,tt=370,ae=1280,it=10,at=5;var ze=class{ctx=null;muted=!1;lastBumpTime=0;lastTileTime=0;ensureContext(){if(this.muted||typeof window>"u")return null;if(!this.ctx){let e=window.AudioContext||window.webkitAudioContext;if(!e)return null;this.ctx=new e}return this.ctx.state==="suspended"&&this.ctx.resume().catch(()=>{}),this.ctx}unlock(){this.ensureContext()}dispose(){this.ctx?.close().catch(()=>{}),this.ctx=null}isMuted(){return this.muted}setMuted(e){this.muted=e}toggleMute(){return this.muted=!this.muted,this.muted||(this.ensureContext(),this.uiClick()),this.muted}playTone(e,i,t,a="sine",s=.16,n=0){let r=this.ensureContext();if(!r)return;let o=r.currentTime+n,d=r.createOscillator(),l=r.createGain();d.type=a,d.frequency.setValueAtTime(Math.max(20,e),o),i!==e&&d.frequency.exponentialRampToValueAtTime(Math.max(20,i),o+t),l.gain.setValueAtTime(1e-4,o),l.gain.linearRampToValueAtTime(s,o+.012),l.gain.exponentialRampToValueAtTime(1e-4,o+t),d.connect(l),l.connect(r.destination),d.start(o),d.stop(o+t+.02)}playNoise(e,i=.14,t=1200,a=0){let s=this.ensureContext();if(!s)return;let n=s.currentTime+a,r=Math.max(1,Math.floor(s.sampleRate*e)),o=s.createBuffer(1,r,s.sampleRate),d=o.getChannelData(0);for(let m=0;m<r;m++)d[m]=Math.random()*2-1;let l=s.createBufferSource();l.buffer=o;let h=s.createBiquadFilter();h.type="bandpass",h.frequency.setValueAtTime(t,n),h.Q.setValueAtTime(1.1,n);let c=s.createGain();c.gain.setValueAtTime(i,n),c.gain.exponentialRampToValueAtTime(1e-4,n+e),l.connect(h),h.connect(c),c.connect(s.destination),l.start(n),l.stop(n+e+.02)}uiClick(){this.playTone(580,860,.07,"triangle",.12)}countdownBeep(e){e?(this.playTone(880,920,.12,"square",.11),this.playTone(1320,1280,.09,"triangle",.09,.06)):this.playTone(540,520,.09,"triangle",.09)}roundStart(){this.playTone(523.25,523.25,.11,"triangle",.14,0),this.playTone(659.25,659.25,.11,"triangle",.14,.11),this.playTone(783.99,1046.5,.28,"sawtooth",.12,.22),this.playTone(1046.5,1046.5,.3,"triangle",.12,.22)}jump(){this.playTone(240,620,.16,"sine",.14),this.playTone(360,740,.12,"triangle",.07,.02)}dash(){this.playNoise(.16,.16,2200),this.playTone(760,290,.16,"sawtooth",.09),this.playTone(1100,1560,.12,"sine",.08,.02)}shieldActivate(){[523.25,659.25,783.99,1046.5].forEach((i,t)=>{this.playTone(i,i*1.03,.18,"triangle",.12,t*.045)})}shieldBlock(){this.playTone(980,1760,.18,"triangle",.18),this.playTone(440,880,.22,"sine",.14,.03),this.playNoise(.14,.12,3400)}tileSafe(e){let i=performance.now();if(!e&&i-this.lastTileTime<140)return;this.lastTileTime=i;let t=e?.12:.045;this.playTone(680,960,.11,"sine",t),e&&this.playTone(1020,1320,.1,"triangle",.08,.04)}bombBounce(e){let i=e?1:.5;this.playNoise(.28,.22*i,420),this.playTone(190,58,.28,"sawtooth",.18*i),this.playTone(280,620,.18,"sine",.14*i,.05),this.playTone(620,260,.2,"triangle",.1*i,.14)}laserCharge(){this.playTone(180,740,.45,"sawtooth",.09),this.playTone(260,980,.45,"sine",.07)}laserZap(){this.playTone(1350,210,.24,"sawtooth",.13),this.playNoise(.2,.14,2600)}gachaSpin(){this.playTone(440,660,.06,"square",.07,0),this.playTone(587,880,.07,"square",.07,.055)}crownCollect(e){let i=e?.15:.05;this.playTone(987.77,1046.5,.11,"triangle",i,0),this.playTone(1318.5,1567.98,.2,"triangle",i,.08)}smokePoof(){this.playNoise(.24,.18,600),this.playTone(340,140,.22,"triangle",.14)}bump(){let e=performance.now();e-this.lastBumpTime<120||(this.lastBumpTime=e,this.playTone(210,130,.065,"sine",.07))}finishPlatform(){this.playTone(659.25,659.25,.1,"triangle",.14,0),this.playTone(783.99,783.99,.1,"triangle",.14,.09),this.playTone(1046.5,1174.66,.24,"triangle",.16,.18)}victoryFanfare(){let e=[[523.25,.12,0],[659.25,.12,.12],[783.99,.12,.24],[1046.5,.22,.36],[880,.12,.58],[1046.5,.45,.72]];for(let[i,t,a]of e)this.playTone(i,i,t,"triangle",.16,a),this.playTone(i*.5,i*.5,t,"sine",.1,a)}eliminationSound(){this.playTone(392,349.23,.18,"triangle",.14,0),this.playTone(349.23,311.13,.18,"triangle",.14,.18),this.playTone(293.66,220,.38,"sawtooth",.11,.36)}},S=new ze;function Ae(f){let e=[...f];for(let i=e.length-1;i>0;i--){let t=Math.floor(Math.random()*(i+1));[e[i],e[t]]=[e[t],e[i]]}return e}function be(f){let e=f*100;return Number.isInteger(Math.round(e*10)/10)?`${e.toFixed(0)}%`:`${e.toFixed(1)}%`}var st=[{best:[5,1],trap:[6,2],risky:[4,3]},{best:[6,1],trap:[9,3],risky:[7,4]},{best:[4,1],trap:[7,3],risky:[5,4]},{best:[7,1],trap:[9,3],risky:[8,4]},{best:[5,1],trap:[8,3],risky:[6,4]},{best:[8,1],trap:[10,3],risky:[7,4]},{best:[5,1],trap:[7,2],risky:[6,4]}],kt=["Laluan Kiri","Laluan Tengah","Laluan Kanan"];function qe(){let f=st[Math.floor(Math.random()*st.length)],e=Ae([f.best,f.trap,f.risky]),i=Me*3+Le*2,t=(L-i)/2;return e.map(([a,s],n)=>{let r=a+s,o=[];for(let d=0;d<re;d++)for(let l=0;l<2;l++)o.push({col:l,row:d,state:"idle",flashTimer:0});return{id:n,label:kt[n],safeCount:a,bombCount:s,totalCount:r,safeProb:a/r,x:t+n*(Me+Le),width:Me,topY:q,bottomY:_,rowsCount:re,tiles:o}})}function ye(f){let e=0;for(let i=1;i<f.length;i++)f[i].safeProb>f[e].safeProb&&(e=i);return e}function Oe(f){let e=0;for(let i=1;i<f.length;i++)f[i].safeCount>f[e].safeCount&&(e=i);return e}function ve(f,e,i,t){let a=ye(f),s=Oe(f),n=f[a],r=f[s],o=f.map((l,h)=>({label:l.label,formula:`P(Selamat) = ${l.safeCount}/${l.totalCount}`,percent:l.safeProb*100,isBest:h===a,isPlayerChoice:h===e,accentColor:h===a?"#22d3ee":h===s?"#f59e0b":"#f43f5e",extraNote:h===a?"Paling Selamat!":h===s&&s!==a?`Perangkap Nombor Besar (${l.safeCount} Selamat)`:`${l.safeCount} Selamat \u2022 ${l.bombCount} Bom`})),d=s!==a?` berbanding ${r.safeCount}/${r.totalCount} (${be(r.safeProb)})`:"";return{round:1,topicBadge:"KEBARANGKALIAN TEORI \u2022 P(A) = n(A) / n(S)",title:"ANALISIS PANTAS: JAMBATAN BOM",headline:`Paling Selamat: ${n.label} \u2014 P(Selamat) = ${n.safeCount}/${n.totalCount} (${be(n.safeProb)})${d}`,takeaway:'Jangan tertipu dengan bilangan jubin "SELAMAT" yang besar \u2014 sentiasa bandingkan nisbah Selamat kepada Jumlah Keseluruhan!',playerDidOptimal:e===a,playerChoiceLabel:e>=0?f[e].label:"Tidak Memilih Laluan",items:o,survivedCount:i,totalPlayers:t,nextRoundLabel:"Pusingan 2: Zon Laser"}}var nt=[[[1,4],[3,5],[5,8],[7,10]],[[1,5],[1,2],[2,3],[7,8]],[[1,6],[2,5],[5,8],[3,4]],[[2,9],[1,2],[3,5],[4,5]],[[1,4],[2,5],[2,3],[5,6]],[[1,5],[3,8],[3,5],[7,9]]],xt=[{name:"Zon Biru",shortName:"BIRU",colorHex:"#38bdf8",glowHex:"rgba(56, 189, 248, 0.7)",fillHex:"rgba(14, 116, 144, 0.42)"},{name:"Zon Merah",shortName:"MERAH",colorHex:"#fb7185",glowHex:"rgba(251, 113, 133, 0.7)",fillHex:"rgba(159, 18, 57, 0.42)"},{name:"Zon Kuning",shortName:"KUNING",colorHex:"#facc15",glowHex:"rgba(250, 204, 21, 0.72)",fillHex:"rgba(161, 98, 7, 0.42)"},{name:"Zon Hijau",shortName:"HIJAU",colorHex:"#34d399",glowHex:"rgba(52, 211, 153, 0.7)",fillHex:"rgba(6, 95, 70, 0.42)"}];function rt(){let f=nt[Math.floor(Math.random()*nt.length)],e=Ae(f),i=(ee+oe)/2,t=(j+le)/2,a=i-Z-ee,s=oe-(i+Z),n=t-Z-j,r=le-(t+Z),o=[{x:ee,y:j,width:a,height:n},{x:i+Z,y:j,width:s,height:n},{x:ee,y:t+Z,width:a,height:r},{x:i+Z,y:t+Z,width:s,height:r}];return xt.map((d,l)=>{let[h,c]=e[l],m=h/c;return{id:l,...d,...o[l],laserNum:h,laserDen:c,laserProb:m,safeProb:1-m,hitFlash:0}})}function we(f){let e=0;for(let i=1;i<f.length;i++)f[i].safeProb>f[e].safeProb&&(e=i);return e}function ke(f,e,i,t){let a=we(f),s=f[a],n=s.laserDen-s.laserNum,r=f.map((o,d)=>{let l=o.laserDen-o.laserNum;return{label:o.name,formula:`P(Selamat) = 1 \u2212 ${o.laserNum}/${o.laserDen} = ${l}/${o.laserDen}`,percent:o.safeProb*100,isBest:d===a,isPlayerChoice:d===e,accentColor:o.colorHex,extraNote:d===a?`Paling Selamat! (Laser hanya ${o.laserNum}/${o.laserDen})`:`Peluang Laser: ${o.laserNum}/${o.laserDen}`}});return{round:2,topicBadge:"PERISTIWA PELENGKAP \u2022 P(A') = 1 \u2212 P(A)",title:"ANALISIS PANTAS: ZON LASER",headline:`Paling Selamat: ${s.name} \u2014 P(Selamat) = 1 \u2212 ${s.laserNum}/${s.laserDen} = ${n}/${s.laserDen} (${be(s.safeProb)})`,takeaway:"Kebarangkalian laser paling kecil menghasilkan kebarangkalian peristiwa pelengkap (selamat) paling tinggi!",playerDidOptimal:e===a,playerChoiceLabel:e>=0?f[e].name:"Di Garisan Tengah",items:r,survivedCount:i,totalPlayers:t,nextRoundLabel:"Pusingan 3: Mesin Gacha Royale"}}var Tt=[{label:"MESIN A",accentColor:"#22d3ee",glowColor:"rgba(34, 211, 238, 0.7)"},{label:"MESIN B",accentColor:"#f472b6",glowColor:"rgba(244, 114, 182, 0.7)"},{label:"MESIN C",accentColor:"#facc15",glowColor:"rgba(250, 204, 21, 0.75)"}];function Mt(f,e,i){for(let s=0;s<40;s++){let n=[],r=0;for(let o=0;o<10;o++){let d=Math.random()<f;d&&r++,n.push(d?"crown":"bomb")}if(r>=e&&r<=i)return n}let t=Math.round((e+i)/2),a=[];for(let s=0;s<10;s++)a.push(s<t?"crown":"bomb");return Ae(a)}function ot(){let f=Ae([{prob:.78,minC:7,maxC:9},{prob:.48,minC:4,maxC:5},{prob:.22,minC:1,maxC:3}]),e=he-X,i=[X+e*.21,X+e*.5,X+e*.79],t=ge+205;return Tt.map((a,s)=>{let n=f[s];return{id:s,label:a.label,accentColor:a.accentColor,glowColor:a.glowColor,x:i[s],y:t,padY:t+104,padRadius:54,trueCrownProb:n.prob,history:Mt(n.prob,n.minC,n.maxC),cooldown:0,maxCooldown:.85,bounceAnim:0,flashColor:a.accentColor,flashTimer:0}})}function te(f){let e=f.history.length,i=0;for(let t of f.history)t==="crown"&&i++;return{crowns:i,total:e,rate:e>0?i/e:0}}function Pe(f,e,i,t){let a=0;for(let o=1;o<f.length;o++)f[o].trueCrownProb>f[a].trueCrownProb&&(a=o);let s=f[a],n=te(s),r=f.map((o,d)=>{let l=te(o);return{label:o.label,formula:`Eksperimen: ${l.crowns}/${l.total} (${be(l.rate)})`,percent:l.rate*100,isBest:d===a,isPlayerChoice:d===e,accentColor:o.accentColor,extraNote:`Peluang Sebenar Tersembunyi: ${Math.round(o.trueCrownProb*100)}% Mahkota`}});return{round:3,topicBadge:"KEBARANGKALIAN EKSPERIMEN \u2022 KEKERAPAN RELATIF",title:"ANALISIS PANTAS: MESIN GACHA ROYALE",headline:`Mesin Terbaik: ${s.label} \u2014 Kekerapan Mahkota ${n.crowns}/${n.total} (${be(n.rate)}) [Sebenar: ${Math.round(s.trueCrownProb*100)}%]`,takeaway:"Semakin banyak bilangan cubaan dilakukan, kebarangkalian eksperimen akan semakin menghampiri kebarangkalian teori sebenar!",playerDidOptimal:e===a,playerChoiceLabel:e>=0?f[e].label:"Tiada Putaran",items:r,survivedCount:i,totalPlayers:t,nextRoundLabel:"Keputusan Akhir Royale"}}var Se=class{screen="menu";round=1;subPhase="intro";players=[];bridges=[];zones=[];laserBeams=[];machines=[];drops=[];particles=[];floatingTexts=[];timer=0;subPhaseTimer=0;lastBeepSec=-1;introBanner="";worldTime=0;camX=L/2;camY=Te/2;shakeTime=0;shakeIntensity=0;flashAlpha=0;flashColor="#ffffff";currentAnalisis=null;analisisTimer=0;finalStats=null;pendingGameOverAfterAnalisis=!1;nextDropId=1;playerPalette=G[0];playerName="ANDA";roundsCleared=0;optimalDecisions=0;totalDecisions=0;probabilitiesBeaten=0;shieldSaved=!1;playerMachineTriggers=[0,0,0];eliminatedOrderCount=0;humanEliminationDelay=-1;input={moveX:0,moveY:0,dashPressed:!1,jumpPressed:!1,shieldPressed:!1};hudCallback;hudEmitAccum=0;constructor(e){this.hudCallback=e,this.setupMenuDemo()}setInput(e){e.moveX!==void 0&&(this.input.moveX=e.moveX),e.moveY!==void 0&&(this.input.moveY=e.moveY),e.dashPressed&&(this.input.dashPressed=!0),e.jumpPressed&&(this.input.jumpPressed=!0),e.shieldPressed&&(this.input.shieldPressed=!0)}triggerDash(){this.input.dashPressed=!0}triggerJump(){this.input.jumpPressed=!0}triggerShield(){this.input.shieldPressed=!0}setPlayerCustomization(e,i){this.playerPalette=e,this.playerName=ne(i)||"ANDA"}setupMenuDemo(){this.screen="menu",this.round=1,this.subPhase="active",this.bridges=qe(),this.zones=[],this.machines=[],this.drops=[],this.laserBeams=[],this.particles=[],this.floatingTexts=[],this.currentAnalisis=null,this.finalStats=null,this.camX=L/2,this.camY=Te/2+20,this.players=[];for(let e=0;e<14;e++){let i=G[e%G.length],t=e%3,a=this.bridges[t];this.players.push(this.createPlayer({id:`demo-${e}`,name:xe[e],isHuman:!1,palette:i,x:a.x+35+Math.random()*(a.width-70),y:q+40+Math.random()*(_-q+60),aiType:"random"}))}this.emitHud()}remotes=new Map;control(e,i){let t=this.remotes.get(this.players[e]?.id);t&&(t.moveX=i.moveX,t.moveY=i.moveY,t.shieldPressed||=i.shieldPressed,t.dashPressed||=i.dashPressed,t.jumpPressed||=i.jumpPressed)}startMatch(e,i,t=[]){this.remotes.clear(),this.input={moveX:0,moveY:0,dashPressed:!1,jumpPressed:!1,shieldPressed:!1},S.unlock(),S.uiClick(),this.playerPalette=e,this.playerName=ne(i)||"ANDA",this.roundsCleared=0,this.optimalDecisions=0,this.totalDecisions=0,this.probabilitiesBeaten=0,this.shieldSaved=!1,this.eliminatedOrderCount=0,this.humanEliminationDelay=-1,this.currentAnalisis=null,this.finalStats=null,this.pendingGameOverAfterAnalisis=!1,this.particles=[],this.floatingTexts=[],this.laserBeams=[],this.drops=[],this.players=[],this.players.push(this.createPlayer({id:"human",name:this.playerName,isHuman:!0,palette:this.playerPalette,x:L/2,y:Be,aiType:"smart"}));let a=["smart","smart","smart","smart","smart","smart","smart","trapped","trapped","trapped","trapped","trapped","trapped","trapped","random","random","random","random","random"];for(let s=0;s<I-1;s++){let n=t[s],r=G[n?.palette??(s+1)%G.length];n&&this.remotes.set(`bot-${s}`,{...this.input}),this.players.push(this.createPlayer({id:`bot-${s}`,name:n?ne(n.name):xe[s%xe.length],isHuman:!!n,palette:r,x:200+Math.random()*(L-400),y:Be-25+Math.random()*65,aiType:a[s]}))}this.screen="playing",this.initRound1(),this.emitHud()}skipAnalisis(){this.screen==="analisis"&&(S.uiClick(),this.finishAnalisisTransition())}createPlayer(e){return{id:e.id,name:e.name,isHuman:e.isHuman,palette:e.palette,x:e.x,y:e.y,z:0,vx:0,vy:0,vz:0,radius:17,facingX:0,facingY:-1,stridePhase:Math.random()*Math.PI*2,squish:1,alive:!0,eliminatedAt:0,eliminationRank:0,eliminationReason:"",finishedRound1:!1,dashCooldown:0,dashTimer:0,dashDirX:0,dashDirY:-1,shieldCharges:e.isHuman?1:0,shieldActive:!1,shieldTimer:0,stunTimer:0,knockoutAnim:0,spinAngle:0,currentBridge:-1,lastCheckedRow:-1,chosenBridge:-1,chosenZone:-1,laserTargeted:!1,laserHitTime:0,laserHitResolved:!1,crowns:0,smokeHits:0,spins:[0,0,0],aiType:e.aiType,aiTargetX:e.x,aiTargetY:e.y,aiDecisionTimer:0,aiChosenBridge:-1,aiChosenZone:-1,aiTargetMachine:-1,aiReactionOffset:.12+Math.random()*.45}}getHuman(){return this.players.find(e=>e.isHuman)}getAliveCount(){let e=0;for(let i of this.players)i.alive&&e++;return e}initRound1(){this.round=1,this.subPhase="intro",this.subPhaseTimer=2.4,this.timer=15,this.lastBeepSec=-1,this.introBanner="LIHAT PAPAN TANDA PELUANG!",this.bridges=qe(),this.zones=[],this.machines=[],this.drops=[],this.laserBeams=[],this.humanEliminationDelay=-1;let e=ye(this.bridges),i=Oe(this.bridges),t=[4,3,5,2,6,1,7,0,8];this.players.forEach((a,s)=>{if(!a.alive)return;let n=s<t.length;if(a.x=n?180+t[s]*110:170+(s-9)*90,a.y=n?662:746,a.z=0,a.vx=0,a.vy=0,a.vz=0,a.facingX=0,a.facingY=-1,a.currentBridge=-1,a.lastCheckedRow=-1,a.chosenBridge=-1,a.finishedRound1=!1,a.dashCooldown=0,a.dashTimer=0,a.stunTimer=0,a.knockoutAnim=0,!a.isHuman){a.aiType==="smart"?a.aiChosenBridge=Math.random()<.82?e:Math.floor(Math.random()*3):a.aiType==="trapped"?a.aiChosenBridge=Math.random()<.78?i:Math.floor(Math.random()*3):a.aiChosenBridge=Math.floor(Math.random()*3);let r=this.bridges[a.aiChosenBridge];a.aiTargetX=r.x+36+Math.random()*(r.width-72),a.aiTargetY=me+(Math.random()-.5)*45}}),this.camX=L/2,this.camY=455,S.countdownBeep(!1)}initRound2(){this.round=2,this.subPhase="intro",this.subPhaseTimer=1.6,this.timer=7,this.lastBeepSec=-1,this.introBanner="KIRA PELUANG SELAMAT: P(A') = 1 \u2212 P(A)!",this.bridges=[],this.zones=rt(),this.machines=[],this.drops=[],this.laserBeams=[],this.humanEliminationDelay=-1;let e=we(this.zones),i=(ee+oe)/2,t=(j+le)/2,a=0;for(let n=1;n<this.zones.length;n++)this.zones[n].laserProb>this.zones[a].laserProb&&(a=n);this.players.filter(n=>n.alive).forEach((n,r)=>{if(r<9?(n.x=i+Math.ceil(r/2)*(r%2?-108:108),n.y=t):(n.x=i+(r%2?-54:54),n.y=t+[-88,88,-176,176,-252,260][Math.floor((r-9)/2)]),n.z=0,n.vx=0,n.vy=0,n.vz=0,n.dashCooldown=0,n.dashTimer=0,n.stunTimer=0,n.knockoutAnim=0,n.chosenZone=-1,n.laserTargeted=!1,n.laserHitResolved=!1,!n.isHuman){n.aiType==="smart"?n.aiChosenZone=Math.random()<.85?e:Math.floor(Math.random()*4):n.aiType==="trapped"?n.aiChosenZone=Math.random()<.65?a:Math.floor(Math.random()*4):n.aiChosenZone=Math.floor(Math.random()*4);let o=this.zones[n.aiChosenZone];n.aiTargetX=o.x+55+Math.random()*(o.width-110),n.aiTargetY=o.y+55+Math.random()*(o.height-110),n.aiDecisionTimer=.25+Math.random()*1.1}}),this.camX=i,this.camY=t,S.countdownBeep(!1)}initRound3(){this.round=3,this.subPhase="intro",this.subPhaseTimer=2,this.timer=25,this.lastBeepSec=-1,this.introBanner="BACA CARTA & KUMPUL MAHKOTA TERBANYAK!",this.bridges=[],this.zones=[],this.laserBeams=[],this.machines=ot(),this.drops=[],this.playerMachineTriggers=[0,0,0],this.humanEliminationDelay=-1;let e=this.players.filter(t=>t.alive),i=(X+he)/2;e.forEach((t,a)=>{let s=a<9?a:a-9;t.x=i+Math.ceil(s/2)*(s%2?-1:1)*(a<9?108:90),t.y=a<9?608:697,t.z=0,t.vx=0,t.vy=0,t.vz=0,t.facingX=0,t.facingY=-1,t.crowns=0,t.smokeHits=0,t.dashCooldown=0,t.dashTimer=0,t.stunTimer=0,t.knockoutAnim=0,t.aiTargetMachine=-1,t.aiDecisionTimer=.2+Math.random()*.5}),this.camX=i,this.camY=445,S.countdownBeep(!1)}update(e){let i=Math.min(e,.05);if(this.worldTime+=i,this.shakeTime>0&&(this.shakeTime=Math.max(0,this.shakeTime-i)),this.flashAlpha>0&&(this.flashAlpha=Math.max(0,this.flashAlpha-i*2.8)),this.updateParticles(i),this.updateFloatingTexts(i),this.screen==="menu"){this.updateMenuDemo(i);return}if(this.screen==="analisis"){this.analisisTimer-=i,this.spawnAmbientConfetti(i,.25),this.analisisTimer<=0&&this.finishAnalisisTransition(),this.emitHudThrottled(i);return}if(this.screen==="gameover"){this.finalStats?.isChampion&&this.spawnAmbientConfetti(i,1.5),this.updateKnockoutPlayers(i);return}if(this.spawnAmbientConfetti(i,this.round===3?.55:.2),this.humanEliminationDelay>0&&(this.humanEliminationDelay-=i,this.humanEliminationDelay<=0)){this.enterEliminationGameOver();return}if(this.subPhase==="intro"){this.subPhaseTimer-=i;let t=Math.ceil(this.subPhaseTimer);t!==this.lastBeepSec&&t>=1&&t<=3&&(this.lastBeepSec=t,S.countdownBeep(!1)),this.round===1&&(this.introBanner=this.subPhaseTimer>1?"LIHAT PAPAN TANDA PELUANG!":"SEDIA... LARI!"),this.subPhaseTimer<=0&&(this.subPhase="active",this.lastBeepSec=-1,this.introBanner="",S.roundStart(),this.emitHud())}else if(this.subPhase==="active"){this.timer=Math.max(0,this.timer-i);let t=Math.ceil(this.timer);t!==this.lastBeepSec&&t<=5&&t>=1&&(this.lastBeepSec=t,S.countdownBeep(t<=3)),this.timer<=0&&this.beginRoundResolving()}else if(this.subPhase==="resolving"&&(this.subPhaseTimer-=i,this.round===2&&this.updateRound2Resolving(i),this.subPhaseTimer<=0)){this.completeRoundResolving();return}this.updatePlayers(i),this.resolvePlayerCollisions(),this.round===1?this.updateRound1World(i):this.round===2?this.updateRound2World(i):this.round===3&&this.updateRound3World(i),this.input.dashPressed=!1,this.input.jumpPressed=!1,this.input.shieldPressed=!1;for(let t of this.remotes.values())t.dashPressed=t.jumpPressed=t.shieldPressed=!1;this.updateCamera(i),this.emitHudThrottled(i)}updateMenuDemo(e){this.spawnAmbientConfetti(e,.6);for(let i of this.players){if(i.stridePhase+=e*11,i.y-=75*e,i.y<q-20){let t=this.bridges[Math.floor(Math.random()*3)];i.x=t.x+35+Math.random()*(t.width-70),i.y=_+70+Math.random()*40}i.z<=0&&Math.random()<e*.4&&(i.vz=260),(i.z>0||i.vz>0)&&(i.z+=i.vz*e,i.vz-=ae*e,i.z<0&&(i.z=0,i.vz=0))}}updateKnockoutPlayers(e){for(let i of this.players)i.knockoutAnim>0&&(i.knockoutAnim=Math.max(0,i.knockoutAnim-e),i.x+=i.vx*e,i.y+=i.vy*e,i.z+=i.vz*e,i.vz-=ae*.72*e,i.spinAngle+=e*14)}updatePlayers(e){let i=this.subPhase==="active"||this.subPhase==="intro"&&this.round===1||this.subPhase==="resolving"&&this.round!==2;for(let t of this.players){if(!t.alive){t.knockoutAnim>0&&(t.knockoutAnim=Math.max(0,t.knockoutAnim-e),t.x+=t.vx*e,t.y+=t.vy*e,t.z+=t.vz*e,t.vz-=ae*.72*e,t.spinAngle+=e*14);continue}t.dashCooldown>0&&(t.dashCooldown=Math.max(0,t.dashCooldown-e)),t.dashTimer>0&&(t.dashTimer=Math.max(0,t.dashTimer-e)),t.stunTimer>0&&(t.stunTimer=Math.max(0,t.stunTimer-e)),t.squish<1&&(t.squish=Math.min(1,t.squish+e*4.5)),t.shieldActive&&this.subPhase==="active"&&(t.shieldTimer-=e,t.shieldTimer<=0&&(t.shieldActive=!1,t.shieldTimer=0)),(t.z>0||t.vz>0)&&(t.z+=t.vz*e,t.vz-=ae*e,t.z<=0&&(t.z=0,t.vz=0,t.squish=.82));let a=0,s=0;if(t.isHuman){let l=this.remotes.get(t.id)??this.input;if(l.shieldPressed&&this.subPhase==="active"&&t.shieldCharges>0&&!t.shieldActive&&t.stunTimer<=0&&(t.shieldCharges-=1,t.shieldActive=!0,t.shieldTimer=it,S.shieldActivate(),this.spawnRing(t.x,t.y,"#38bdf8",58),this.spawnSparkBurst(t.x,t.y,14,"#67e8f9"),this.addFloatingText("PERISAI AKTIF!",t.x,t.y-34,"#38bdf8",1.15),this.emitHud()),l.jumpPressed&&t.z===0&&t.stunTimer<=0&&i&&(t.vz=tt,t.squish=1.18,S.jump(),this.spawnDustPuff(t.x,t.y,5)),i&&t.stunTimer<=0){a=l.moveX,s=l.moveY;let h=Math.hypot(a,s);if(h>1&&(a/=h,s/=h),l.dashPressed&&t.dashCooldown<=0&&this.subPhase==="active"){let c=h>.1?a:t.facingX,m=h>.1?s:t.facingY,k=Math.hypot(c,m)||1;t.dashDirX=c/k,t.dashDirY=m/k,t.dashTimer=de,t.dashCooldown=ie,t.squish=.84,S.dash(),this.spawnSparkBurst(t.x,t.y,10,"#22d3ee"),this.addFloatingText("DASH!",t.x,t.y-26,"#22d3ee",.9)}}}else if(i&&t.stunTimer<=0){let l=this.computeBotDirection(t,e);a=l.x,s=l.y}let n=this.subPhase==="resolving"&&this.round===2?.18:1;if(t.dashTimer>0)t.vx=t.dashDirX*He,t.vy=t.dashDirY*He,Math.random()<.75&&this.particles.push({kind:"trail",x:t.x,y:t.y,z:t.z+10,vx:0,vy:0,vz:0,size:13,color:t.palette.accent,alpha:.55,life:.22,maxLife:.22,rotation:0,vRot:0});else if(t.stunTimer>0)t.vx*=Math.pow(.05,e),t.vy*=Math.pow(.05,e);else{let l=a*_e*n*(t.isHuman?1.04:.92),h=s*_e*n*(t.isHuman?1.04:.92),c=1-Math.exp(-15*e);t.vx+=(l-t.vx)*c,t.vy+=(h-t.vy)*c}let r=t.x,o=t.y;t.x+=t.vx*e,t.y+=t.vy*e;let d=Math.hypot(t.vx,t.vy);d>22&&(t.facingX=t.vx/d,t.facingY=t.vy/d,t.stridePhase+=e*(8+d*.032)),this.constrainPlayerToArena(t,r,o)}}computeBotDirection(e,i){if(this.subPhase==="intro")return{x:0,y:0};if(this.round===1){if(e.finishedRound1){e.z===0&&Math.random()<i*1.1&&(e.vz=240);let d=e.aiTargetX-e.x,l=me-12-e.y,h=Math.hypot(d,l);return h>18?{x:d/h*.5,y:l/h*.5}:{x:0,y:0}}let t=this.bridges[e.aiChosenBridge]??this.bridges[1],a=e.aiTargetX,s=me;e.y>_+6&&(a=Math.max(t.x+30,Math.min(t.x+t.width-30,e.aiTargetX)),s=Math.abs(e.x-a)>42?_+30:me),e.dashCooldown<=0&&e.y<_&&e.y>q+40&&Math.random()<i*.35&&(e.dashDirX=0,e.dashDirY=-1,e.dashTimer=de*.85,e.dashCooldown=ie*1.5);let n=a-e.x,r=s-e.y,o=Math.hypot(n,r)||1;return{x:n/o,y:r/o}}if(this.round===2){if(e.aiDecisionTimer-=i,e.aiDecisionTimer>0)return{x:0,y:0};let t=e.aiTargetX-e.x,a=e.aiTargetY-e.y,s=Math.hypot(t,a);return s<16?{x:0,y:0}:(this.timer<2.2&&s>100&&e.dashCooldown<=0&&Math.random()<i*2&&(e.dashDirX=t/s,e.dashDirY=a/s,e.dashTimer=de*.85,e.dashCooldown=ie*1.5),{x:t/s,y:a/s})}if(this.round===3){for(let h of this.drops)if(!h.done&&h.type==="bomb"&&h.z<40){let c=Math.hypot(e.x-h.x,e.y-h.y);if(c<82&&(e.aiType==="smart"||Math.random()<.45)){let m=(e.x-h.x)/(c||1),k=(e.y-h.y)/(c||1);return e.dashCooldown<=0&&c<52&&e.aiType==="smart"&&(e.dashDirX=m,e.dashDirY=k,e.dashTimer=de*.8,e.dashCooldown=ie*1.4),{x:m,y:k}}}let t=null,a=230;for(let h of this.drops)if(!h.done&&h.type==="crown"){let c=Math.hypot(h.x-e.x,h.y-e.y);c<a&&(a=c,t=h)}if(t){let h=t.x-e.x,c=t.y-e.y,m=Math.hypot(h,c)||1;return e.aiType==="smart"&&e.dashCooldown<=0&&m>75&&m<170&&Math.random()<i*2.5&&(e.dashDirX=h/m,e.dashDirY=c/m,e.dashTimer=de*.85,e.dashCooldown=ie*1.3),{x:h/m,y:c/m}}if(e.aiDecisionTimer-=i,e.aiTargetMachine<0||e.aiDecisionTimer<=0)if(e.aiDecisionTimer=1.6+Math.random()*2.2,e.aiType==="smart"){let h=0,c=-1;for(let m of this.machines){let k=te(m).rate;k>c&&(c=k,h=m.id)}e.aiTargetMachine=Math.random()<.85?h:Math.floor(Math.random()*3)}else e.aiType,e.aiTargetMachine=Math.floor(Math.random()*3);let s=this.machines[e.aiTargetMachine]??this.machines[0],n=s.x+Math.sin(this.worldTime*1.7+e.stridePhase*.1)*20,r=s.padY+6,o=n-e.x,d=r-e.y,l=Math.hypot(o,d);return l<18?{x:0,y:0}:{x:o/l,y:d/l}}return{x:0,y:0}}constrainPlayerToArena(e,i,t){let a=e.radius;if(this.round===1){if(this.subPhase==="intro"&&e.y<_+18&&(e.y=_+18),e.x=Math.max(135+a,Math.min(L-135-a,e.x)),e.y=Math.max(142+a,Math.min(770-a,e.y)),e.y<_&&e.y>q){let s=null;for(let n of this.bridges)if(i>=n.x-4&&i<=n.x+n.width+4){s=n;break}if(!s)if(t>=_)e.y=_;else if(t<=q)e.y=q;else{let n=this.bridges[0],r=1/0;for(let o of this.bridges){let d=o.x+o.width/2,l=Math.abs(e.x-d);l<r&&(r=l,n=o)}s=n}s&&(e.currentBridge=s.id,e.x=Math.max(s.x+a+8,Math.min(s.x+s.width-a-8,e.x)))}else e.currentBridge=-1;return}if(this.round===2){e.x=Math.max(ee+a+6,Math.min(oe-a-6,e.x)),e.y=Math.max(j+a+6,Math.min(le-a-6,e.y));return}if(this.round===3){e.x=Math.max(X+a+8,Math.min(he-a-8,e.x)),e.y=Math.max(ge+a+8,Math.min(Ne-a-8,e.y));for(let s of this.machines){let n=e.x-s.x,r=e.y-(s.y+8),o=54+a,d=Math.hypot(n,r);if(d<o&&d>.001){let l=o-d;e.x+=n/d*l,e.y+=r/d*l}}}}resolvePlayerCollisions(){let e=this.players;for(let i=0;i<e.length;i++){let t=e[i];if(t.alive)for(let a=i+1;a<e.length;a++){let s=e[a];if(!s.alive||Math.abs(t.z-s.z)>28)continue;let n=s.x-t.x,r=s.y-t.y,o=t.radius+s.radius-2,d=n*n+r*r;if(d<o*o&&d>1e-4){let l=Math.sqrt(d),h=(o-l)*.5,c=n/l,m=r/l;t.x-=c*h,t.y-=m*h,s.x+=c*h,s.y+=m*h;let k=t.dashTimer>0||s.dashTimer>0?115:38;t.vx-=c*k,t.vy-=m*k,s.vx+=c*k,s.vy+=m*k,(t.isHuman||s.isHuman)&&(S.bump(),t.squish=Math.min(t.squish,.9),s.squish=Math.min(s.squish,.9))}}}}updateRound1World(e){for(let s of this.bridges)for(let n of s.tiles)n.flashTimer>0&&(n.flashTimer=Math.max(0,n.flashTimer-e));if(this.subPhase!=="active")return;let i=(_-q)/re,t=0,a=0;for(let s of this.players)if(s.alive){if(t++,!s.finishedRound1&&s.y<=q-6&&(s.finishedRound1=!0,s.isHuman?(S.finishPlatform(),this.spawnConfettiBurst(s.x,s.y,26),this.addFloatingText("LAYAK KE PUSINGAN 2!",s.x,s.y-36,"#facc15",1.2)):this.spawnSparkBurst(s.x,s.y,8,"#facc15")),s.finishedRound1){a++;continue}if(s.currentBridge>=0&&s.y<_-10&&s.y>q+4){let n=this.bridges[s.currentBridge],r=_-s.y,o=Math.min(re-1,Math.max(0,Math.floor(r/i)));if(o>s.lastCheckedRow){s.lastCheckedRow=o,s.chosenBridge=n.id;let d=s.x<n.x+n.width/2?0:1,l=n.tiles.find(c=>c.row===o&&c.col===d);Math.random()<n.safeProb?(l&&(l.state="safe",l.flashTimer=.85),S.tileSafe(s.isHuman),this.spawnSparkBurst(s.x,s.y,s.isHuman?10:4,"#34d399"),s.isHuman&&(this.probabilitiesBeaten++,this.addFloatingText("SELAMAT!",s.x,s.y-30,"#34d399",1))):(l&&(l.state="bomb",l.flashTimer=1.25),this.spawnComicBombExplosion(s.x,s.y),s.shieldActive?(s.shieldActive=!1,s.shieldTimer=0,s.vz=260,this.shieldSaved=!0,S.shieldBlock(),this.triggerShake(10,.25),this.triggerFlash("#38bdf8",.35),this.spawnRing(s.x,s.y,"#38bdf8",75),this.addFloatingText("PERISAI SELAMATKAN!",s.x,s.y-38,"#38bdf8",1.25),this.emitHud()):(S.bombBounce(s.isHuman),s.isHuman?(this.triggerShake(18,.45),this.triggerFlash("#fb923c",.42)):this.triggerShake(5,.18),this.addFloatingText("BOOM!",s.x,s.y-34,"#facc15",s.isHuman?1.35:.95),this.eliminatePlayer(s,`Terkena bom di ${n.label}`)))}}}t>0&&a===t&&this.humanEliminationDelay<0&&(this.timer=0,this.beginRoundResolving())}updateRound2World(e){for(let i of this.zones)i.hitFlash>0&&(i.hitFlash=Math.max(0,i.hitFlash-e*2.2));for(let i=this.laserBeams.length-1;i>=0;i--)this.laserBeams[i].life-=e,this.laserBeams[i].life<=0&&this.laserBeams.splice(i,1)}getZoneAtPoint(e,i){for(let t of this.zones)if(e>=t.x&&e<=t.x+t.width&&i>=t.y&&i<=t.y+t.height)return t.id;return-1}startRound2Resolving(){S.laserCharge(),this.introBanner="LASER MENGIMBAS!";for(let e of this.players){if(!e.alive)continue;let i=this.getZoneAtPoint(e.x,e.y);e.chosenZone=i;let t=i>=0?this.zones[i].laserProb:.85;e.laserTargeted=Math.random()<t,e.laserHitTime=.45+Math.random()*1.1,e.laserHitResolved=!1}for(let e of this.zones){let i=Math.max(2,Math.round(e.laserProb*10));for(let t=0;t<i;t++){let a=t%2===0,s=(t+.5)/i;this.laserBeams.push({x1:a?e.x+e.width*s:e.x,y1:a?e.y:e.y+e.height*s,x2:a?e.x+e.width*s:e.x+e.width,y2:a?e.y+e.height:e.y+e.height*s,color:e.colorHex,width:4+e.laserProb*6,life:1.9+Math.random()*.4,maxLife:2.3})}e.hitFlash=Math.min(1,e.laserProb+.2)}}updateRound2Resolving(e){let i=2.6-this.subPhaseTimer;for(let t of this.players)if(!(!t.alive||t.laserHitResolved)&&i>=t.laserHitTime){t.laserHitResolved=!0;let a=t.chosenZone>=0?this.zones[t.chosenZone]:null,s=a?a.name:"Garisan Tengah";t.laserTargeted?(this.laserBeams.push({x1:t.x+(Math.random()-.5)*140,y1:j-90,x2:t.x,y2:t.y,color:"#ff2e63",width:12,life:.45,maxLife:.45,targetPlayerId:t.id}),S.laserZap(),t.shieldActive?(t.shieldActive=!1,t.shieldTimer=0,this.shieldSaved=!0,S.shieldBlock(),this.triggerShake(11,.28),this.triggerFlash("#38bdf8",.32),this.spawnRing(t.x,t.y,"#38bdf8",74),this.spawnSparkBurst(t.x,t.y,18,"#67e8f9"),this.addFloatingText("PERISAI TANGKIS LASER!",t.x,t.y-38,"#38bdf8",1.2),this.emitHud()):(this.spawnComicBombExplosion(t.x,t.y),t.isHuman?(this.triggerShake(18,.45),this.triggerFlash("#fb7185",.42)):this.triggerShake(5,.16),this.addFloatingText("ZAP!",t.x,t.y-34,"#fb7185",t.isHuman?1.35:.95),this.eliminatePlayer(t,`Terkena laser di ${s}`))):t.isHuman&&(this.probabilitiesBeaten++,this.spawnSparkBurst(t.x,t.y,14,"#34d399"),this.addFloatingText("SELAMAT!",t.x,t.y-34,"#34d399",1.2))}}updateRound3World(e){for(let i of this.machines)if(i.cooldown>0&&(i.cooldown=Math.max(0,i.cooldown-e)),i.bounceAnim>0&&(i.bounceAnim=Math.max(0,i.bounceAnim-e*3.5)),i.flashTimer>0&&(i.flashTimer=Math.max(0,i.flashTimer-e*2.5)),this.subPhase==="active"&&i.cooldown<=0){let t=null,a=1/0;for(let s of this.players){if(!s.alive||s.stunTimer>0)continue;let n=Math.hypot(s.x-i.x,s.y-i.padY);n<=i.padRadius&&n<a&&(a=n,t=s)}t&&this.triggerGachaMachine(i,t)}for(let i=this.drops.length-1;i>=0;i--){let t=this.drops[i];if(t.done){this.drops.splice(i,1);continue}if(t.age+=e,t.x+=t.vx*e,t.y+=t.vy*e,t.vx*=Math.pow(.08,e),t.vy*=Math.pow(.08,e),(t.z>0||t.vz!==0)&&(t.z+=t.vz*e,t.vz-=ae*.9*e,t.z<=0&&(t.z=0,Math.abs(t.vz)>95?t.vz=-t.vz*.35:t.vz=0)),t.x=Math.max(X+30,Math.min(he-30,t.x)),t.y=Math.max(ge+120,Math.min(Ne-30,t.y)),t.type==="crown"){if(t.age>.22&&t.z<28){let a=this.players.find(s=>s.id===t.preferredPlayerId&&s.alive&&s.stunTimer<=0);if(a){let s=a.x-t.x,n=a.y-t.y,r=Math.hypot(s,n);r<115&&r>1&&(t.x+=s/r*260*e,t.y+=n/r*260*e)}}if(t.age>.16)for(let a of this.players){if(!a.alive||a.stunTimer>0)continue;if(Math.hypot(a.x-t.x,a.y-t.y)<a.radius+20&&t.z<42){t.done=!0,a.crowns+=1,S.crownCollect(a.isHuman),this.spawnSparkBurst(t.x,t.y,a.isHuman?14:6,"#facc15"),a.isHuman&&(this.probabilitiesBeaten++,this.addFloatingText("+1 MAHKOTA!",a.x,a.y-34,"#facc15",1.15)),this.emitHud();break}}t.age>9&&(t.done=!0)}else t.fuseTimer-=e,t.fuseTimer<=0&&(t.done=!0,this.explodeSmokeBomb(t))}}triggerGachaMachine(e,i){e.cooldown=e.maxCooldown,e.bounceAnim=1,i.isHuman&&(i.spins[e.id]++,this.playerMachineTriggers[e.id]=(this.playerMachineTriggers[e.id]||0)+1,S.gachaSpin());let t=Math.random()<e.trueCrownProb,a=t?"crown":"bomb";e.history.push(a),e.flashColor=t?"#facc15":"#a855f7",e.flashTimer=1;let s=Math.PI*.5+(Math.random()-.5)*1.15,n=t?160+Math.random()*90:120+Math.random()*85;this.drops.push({id:this.nextDropId++,type:a,machineId:e.id,x:e.x,y:e.y+42,z:52,vx:Math.cos(s)*n,vy:Math.sin(s)*n+70,vz:245,fuseTimer:.72,maxFuse:.72,age:0,done:!1,preferredPlayerId:i.id})}explodeSmokeBomb(e){S.smokePoof(),this.spawnRing(e.x,e.y,"#c084fc",78);for(let t=0;t<12;t++){let a=Math.random()*Math.PI*2,s=40+Math.random()*115;this.particles.push({kind:"smoke",x:e.x,y:e.y,z:8,vx:Math.cos(a)*s,vy:Math.sin(a)*s,vz:45+Math.random()*75,size:16+Math.random()*18,color:t%3===0?"#d8b4fe":"#f1f5f9",alpha:.9,life:.65+Math.random()*.25,maxLife:.9,rotation:Math.random()*Math.PI*2,vRot:(Math.random()-.5)*4})}for(let t of this.players){if(!t.alive)continue;let a=t.x-e.x,s=t.y-e.y,n=Math.hypot(a,s);if(n<78&&t.z<36)if(t.shieldActive)t.shieldActive=!1,t.shieldTimer=0,this.shieldSaved=!0,S.shieldBlock(),this.spawnRing(t.x,t.y,"#38bdf8",68),this.addFloatingText("PERISAI ELAK BOM!",t.x,t.y-36,"#38bdf8",1.15),this.emitHud();else{let r=a/(n||1),o=s/(n||1);t.vx=r*360,t.vy=o*360,t.vz=220,t.stunTimer=.92,t.smokeHits+=1,t.isHuman&&(this.triggerShake(12,.3),this.triggerFlash("#a855f7",.28),this.addFloatingText("PENING!",t.x,t.y-34,"#e879f9",1.15))}}}beginRoundResolving(){if(this.subPhase="resolving",this.round===1){this.subPhaseTimer=1.6;for(let e of this.bridges)for(let i of e.tiles)i.state="shattered";for(let e of this.players)e.alive&&!e.finishedRound1&&(this.spawnComicBombExplosion(e.x,e.y),this.eliminatePlayer(e,"Masa tamat sebelum tiba di garisan penamat"));this.introBanner="MASA TAMAT!",this.emitHud();return}if(this.round===2){this.subPhaseTimer=2.6,this.startRound2Resolving(),this.emitHud();return}if(this.round===3){this.subPhaseTimer=1.8;let i=this.getRound3Ranking()[0],t=this.getHuman();t&&i&&i.id===t.id?(this.introBanner="JUARA ROYALE!",S.victoryFanfare(),this.spawnConfettiBurst(t.x,t.y,65)):(this.introBanner="MASA TAMAT!",S.finishPlatform(),i&&this.spawnConfettiBurst(i.x,i.y,40)),this.emitHud()}}completeRoundResolving(){let e=this.players.find(i=>i.isHuman&&i.alive);if(!e){this.finalStats?!this.getAliveCount()||this.round===3?this.screen="gameover":this.round===1?this.initRound2():this.initRound3():this.enterEliminationGameOver();return}if(this.round===1){this.roundsCleared=1,this.totalDecisions++;let i=ye(this.bridges);e.chosenBridge===i&&this.optimalDecisions++,this.currentAnalisis=ve(this.bridges,e.chosenBridge,this.getAliveCount(),I),this.pendingGameOverAfterAnalisis=!1,this.enterAnalisisScreen();return}if(this.round===2){this.roundsCleared=2,this.totalDecisions++;let i=we(this.zones);e.chosenZone===i&&this.optimalDecisions++,this.currentAnalisis=ke(this.zones,e.chosenZone,this.getAliveCount(),I),this.pendingGameOverAfterAnalisis=!1,this.enterAnalisisScreen();return}if(this.round===3){this.roundsCleared=3,this.totalDecisions++;let i=-1,t=0;for(let o=0;o<3;o++)this.playerMachineTriggers[o]>t&&(t=this.playerMachineTriggers[o],i=o);let a=0;for(let o=1;o<this.machines.length;o++)this.machines[o].trueCrownProb>this.machines[a].trueCrownProb&&(a=o);i===a&&this.optimalDecisions++;let n=this.getRound3Ranking().findIndex(o=>o.isHuman)+1,r=n===1;this.currentAnalisis=Pe(this.machines,i,this.getAliveCount(),I),this.finalStats={placement:n>0?n:this.getAliveCount(),totalPlayers:I,isChampion:r,roundsCleared:3,optimalDecisions:this.optimalDecisions,totalDecisions:this.totalDecisions,probabilitiesBeaten:this.probabilitiesBeaten,shieldSaved:this.shieldSaved,crownsCollected:e.crowns,eliminationReason:r?"Anda menguasai semua pusingan & menjuarai Mesin Gacha Royale!":`Tamat di tempat #${n} dengan ${e.crowns} Mahkota.`,lastAnalisis:this.currentAnalisis},this.pendingGameOverAfterAnalisis=!0,this.enterAnalisisScreen()}}enterAnalisisScreen(){this.screen="analisis",this.analisisTimer=at,this.emitHud()}finishAnalisisTransition(){if(this.pendingGameOverAfterAnalisis){this.screen="gameover",this.emitHud();return}this.screen="playing",this.round===1?this.initRound2():this.round===2&&this.initRound3(),this.emitHud()}eliminatePlayer(e,i){e.alive&&(e.alive=!1,this.eliminatedOrderCount++,e.eliminationRank=Math.max(1,I-this.eliminatedOrderCount+1),e.eliminationReason=i,e.eliminatedAt=this.worldTime,e.knockoutAnim=1.25,e.vz=470,e.vx=(Math.random()-.5)*320,e.vy=160+Math.random()*120,e.isHuman&&!this.players.some(t=>t.isHuman&&t.alive)&&(S.eliminationSound(),this.humanEliminationDelay=1.35),this.emitHud())}enterEliminationGameOver(){let e=this.getHuman();if(!e)return;let i=null;if(this.round===1&&this.bridges.length>0){this.totalDecisions++;let t=ye(this.bridges);e.chosenBridge===t&&this.optimalDecisions++,i=ve(this.bridges,e.chosenBridge,this.getAliveCount(),I)}else if(this.round===2&&this.zones.length>0){this.totalDecisions++;let t=we(this.zones);e.chosenZone===t&&this.optimalDecisions++,i=ke(this.zones,e.chosenZone,this.getAliveCount(),I)}this.finalStats={placement:e.eliminationRank||Math.max(2,this.getAliveCount()+1),totalPlayers:I,isChampion:!1,roundsCleared:this.roundsCleared,optimalDecisions:this.optimalDecisions,totalDecisions:Math.max(1,this.totalDecisions),probabilitiesBeaten:this.probabilitiesBeaten,shieldSaved:this.shieldSaved,crownsCollected:e.crowns,eliminationReason:e.eliminationReason||"Tersingkir di arena!",lastAnalisis:i},this.screen="gameover",this.emitHud()}finishBotRounds(){if(this.screen!=="gameover"||this.round===3||!this.getAliveCount()||!this.finalStats||this.players.some(i=>i.isHuman&&i.alive))return;let e=S.isMuted();try{for(S.setMuted(!0),this.humanEliminationDelay=-1,this.screen="playing";this.screen==="playing";)this.update(.025)}finally{S.setMuted(e)}}getFinalRanking(){return[...this.getRound3Ranking(),...this.players.filter(e=>!e.alive).sort((e,i)=>e.eliminationRank-i.eliminationRank)]}getRound3Ranking(){return this.players.filter(e=>e.alive).sort((e,i)=>i.crowns!==e.crowns?i.crowns-e.crowns:e.smokeHits!==i.smokeHits?e.smokeHits-i.smokeHits:Number(i.isHuman)-Number(e.isHuman))}updateCamera(e){let i=this.getHuman(),t=L/2,a=Te/2;i&&(i.alive||i.knockoutAnim>0)&&(this.round===1?(t=L/2+(i.x-L/2)*.26,a=440+(i.y-440)*.16):this.round===2?(t=L/2+(i.x-L/2)*.18,a=445+(i.y-445)*.16):(t=L/2+(i.x-L/2)*.2,a=450+(i.y-450)*.16));let s=1-Math.exp(-6.5*e);this.camX+=(t-this.camX)*s,this.camY+=(a-this.camY)*s}triggerShake(e,i){this.shakeIntensity=Math.max(this.shakeIntensity,e),this.shakeTime=Math.max(this.shakeTime,i)}triggerFlash(e,i){this.flashColor=e,this.flashAlpha=Math.max(this.flashAlpha,i)}spawnComicBombExplosion(e,i){this.spawnRing(e,i,"#facc15",70);for(let t=0;t<10;t++){let a=t/10*Math.PI*2+Math.random()*.4,s=45+Math.random()*110;this.particles.push({kind:"smoke",x:e,y:i,z:10,vx:Math.cos(a)*s,vy:Math.sin(a)*s,vz:55+Math.random()*90,size:16+Math.random()*18,color:t%3===0?"#fef3c7":"#ffffff",alpha:.95,life:.65+Math.random()*.3,maxLife:.95,rotation:Math.random()*Math.PI*2,vRot:(Math.random()-.5)*3})}for(let t=0;t<8;t++){let a=Math.random()*Math.PI*2,s=110+Math.random()*165;this.particles.push({kind:"star",x:e,y:i,z:16,vx:Math.cos(a)*s,vy:Math.sin(a)*s,vz:140+Math.random()*140,size:10+Math.random()*8,color:t%2===0?"#facc15":"#fb923c",alpha:1,life:.75+Math.random()*.25,maxLife:1,rotation:Math.random()*Math.PI*2,vRot:(Math.random()-.5)*10})}}spawnSparkBurst(e,i,t,a){for(let s=0;s<t;s++){let n=Math.random()*Math.PI*2,r=70+Math.random()*160;this.particles.push({kind:"spark",x:e,y:i,z:12,vx:Math.cos(n)*r,vy:Math.sin(n)*r,vz:70+Math.random()*120,size:4+Math.random()*4,color:a,alpha:1,life:.4+Math.random()*.25,maxLife:.65,rotation:0,vRot:0})}}spawnDustPuff(e,i,t){for(let a=0;a<t;a++){let s=Math.random()*Math.PI*2;this.particles.push({kind:"smoke",x:e,y:i,z:2,vx:Math.cos(s)*45,vy:Math.sin(s)*45,vz:20,size:7+Math.random()*6,color:"#e0f2fe",alpha:.65,life:.32,maxLife:.32,rotation:0,vRot:0})}}spawnRing(e,i,t,a){this.particles.push({kind:"ring",x:e,y:i,z:2,vx:0,vy:0,vz:0,size:a,color:t,alpha:.9,life:.38,maxLife:.38,rotation:0,vRot:0})}spawnConfettiBurst(e,i,t){let a=["#facc15","#22d3ee","#f472b6","#34d399","#a78bfa","#fb923c"];for(let s=0;s<t;s++){let n=Math.random()*Math.PI*2,r=65+Math.random()*210;this.particles.push({kind:"confetti",x:e,y:i,z:28,vx:Math.cos(n)*r,vy:Math.sin(n)*r,vz:160+Math.random()*220,size:6+Math.random()*6,color:a[s%a.length],alpha:1,life:1.5+Math.random()*.9,maxLife:2.4,rotation:Math.random()*Math.PI*2,vRot:(Math.random()-.5)*10})}}spawnAmbientConfetti(e,i){if(Math.random()>e*14*i)return;let t=["#facc15","#22d3ee","#f472b6","#34d399","#c084fc"];this.particles.push({kind:"confetti",x:90+Math.random()*(L-180),y:70+Math.random()*140,z:180+Math.random()*80,vx:(Math.random()-.5)*35,vy:28+Math.random()*35,vz:-38-Math.random()*28,size:5+Math.random()*5,color:t[Math.floor(Math.random()*t.length)],alpha:.85,life:2.8,maxLife:2.8,rotation:Math.random()*Math.PI*2,vRot:(Math.random()-.5)*6})}addFloatingText(e,i,t,a,s=1){this.floatingTexts.push({text:e,x:i,y:t,z:24,color:a,strokeColor:"#120636",scale:s,life:1.05,maxLife:1.05})}updateParticles(e){for(let i=this.particles.length-1;i>=0;i--){let t=this.particles[i];if(t.life-=e,t.life<=0){this.particles.splice(i,1);continue}t.x+=t.vx*e,t.y+=t.vy*e,t.z=Math.max(0,t.z+t.vz*e),t.rotation+=t.vRot*e,t.kind==="star"||t.kind==="spark"?t.vz-=ae*.5*e:t.kind==="smoke"?(t.vx*=Math.pow(.25,e),t.vy*=Math.pow(.25,e),t.size+=e*14):t.kind==="confetti"&&(t.vx+=Math.sin(this.worldTime*6+t.rotation)*18*e,t.vz>-55&&(t.vz-=220*e))}this.particles.length>360&&this.particles.splice(0,this.particles.length-360)}updateFloatingTexts(e){for(let i=this.floatingTexts.length-1;i>=0;i--){let t=this.floatingTexts[i];t.life-=e,t.z+=e*44,t.life<=0&&this.floatingTexts.splice(i,1)}}emitHudThrottled(e){this.hudEmitAccum+=e,this.hudEmitAccum>=.06&&(this.hudEmitAccum=0,this.emitHud())}emitHud(){let e=this.getHuman(),i=et[this.round],t=[];this.round===3&&(t=this.getRound3Ranking().slice(0,4).map(a=>({id:a.id,name:a.name,crowns:a.crowns,isHuman:a.isHuman,color:a.palette.hoodie}))),this.hudCallback({screen:this.screen,round:this.round,roundTitle:i.title,roundSubTitle:i.subtitle,subPhase:this.subPhase,introBanner:this.introBanner,timerSeconds:this.timer,aliveCount:this.getAliveCount(),totalPlayers:I,dashCooldownRatio:e?e.dashCooldown/ie:0,shieldCharges:e?e.shieldCharges:0,shieldActive:e?e.shieldActive:!1,shieldTimer:e?e.shieldTimer:0,playerAlive:e?e.alive:!1,playerCrowns:e?e.crowns:0,leaderboard:t,analisis:this.currentAnalisis,analisisTimeLeft:Math.max(0,this.analisisTimer),stats:this.finalStats,muted:S.isMuted()})}};var K=()=>({moveX:0,moveY:0,dashPressed:!1,jumpPressed:!1,shieldPressed:!1});function Ye(f){if(!f||!/^[a-f0-9]{24}$/.test(f.id)||!Number.isInteger(f.palette)||!G[f.palette]||typeof f.name!="string")throw Error("member");return{id:f.id,palette:f.palette,name:ne(f.name)}}function At(f){let e=i=>Number.isFinite(i)?Math.max(-1,Math.min(1,i)):0;return{moveX:e(f.moveX),moveY:e(f.moveY),dashPressed:!!f.dashPressed,jumpPressed:!!f.jumpPressed,shieldPressed:!!f.shieldPressed}}var ce=["x","y","z","vx","vy","vz","facingX","facingY","stridePhase","squish","alive","eliminationRank","eliminationReason","finishedRound1","dashCooldown","dashTimer","shieldActive","shieldTimer","shieldCharges","stunTimer","knockoutAnim","spinAngle","crowns","smokeHits","chosenBridge","chosenZone"],Re=class{constructor(e,i,t){this.cfg=e;this.sendPacket=i;let a=t??Array.from(crypto.getRandomValues(new Uint8Array(12)),s=>s.toString(16).padStart(2,"0")).join("");this.me=Ye({id:a,name:e.name,palette:e.palette}),e.host&&(this.roster=[{...this.me,name:this.me.name||"P1"}],e.room||this.start())}cfg;game=new Se(()=>{});me;roster=[];reviews=[];eliminated=new Set;index=0;status="waiting";paused=!1;lastSeen=new Map;lastInput=new Map;lastPing=-1/0;lastSent=-1/0;lastHost=performance.now();lastControl="";queued=K();serial=0;owner="";received=-1;target=[];gameId=0;closed=!1;hostPaused=!1;sendPacket;get local(){return this.game.players[this.index]}get watching(){return!!this.local&&!this.local.alive}get playing(){return this.status==="playing"}get stopped(){return this.paused||this.hostPaused}get waitingForHost(){return this.hostPaused}send(e){this.cfg.room&&!this.closed&&this.sendPacket(JSON.stringify({from:this.me.id,...e},(i,t)=>typeof t=="number"?Math.round(t*1e3)/1e3:t),e.kind,e.to)}loadPlayers(){let[e,...i]=this.roster;this.index=this.roster.findIndex(t=>t.id===this.me.id),this.game.startMatch(G[e.palette],e.name,i),this.status="playing",this.target=[],this.reviews=this.roster.map(()=>[]),this.eliminated.clear(),this.paused=!1,this.queued=K(),this.lastControl="",this.lastSent=-1/0}start(){!this.cfg.host||this.cfg.room&&this.roster.length<2||(this.gameId++,this.loadPlayers())}lobby(){this.cfg.host&&(this.roster=this.roster.filter((e,i)=>i===0||performance.now()-(this.lastSeen.get(e.id)??0)<7500),this.status="waiting",this.lastPing=-1/0)}leave(){this.send({kind:"leave"}),this.closed=!0}offline(){this.cfg.room&&(this.status="offline")}connected(){this.lastHost=performance.now(),this.lastPing=-1/0}dropPeer(e){let i=this.roster.findIndex(t=>t.id===e);!this.cfg.host||i<=0||(this.lastSeen.delete(e),this.lastInput.delete(e),this.playing?this.game.control(i,K()):this.roster.splice(i,1),this.lastPing=-1/0)}receive(e,i){if(!(!this.cfg.room||this.closed||!["playing","waiting"].includes(this.status)))try{let t=JSON.parse(e);if(!t||!/^[a-f0-9]{24}$/.test(t.from)||t.from===this.me.id||i!==void 0&&i!==t.from)return;let a=performance.now();if(this.cfg.host){let n=this.roster.findIndex(r=>r.id===t.from);if(t.kind==="hello"){let r=Ye(t.player);if(r.id!==t.from)return;if(n<0){if(this.playing||this.roster.length>=I){this.send({kind:"reject",to:t.from,reason:this.playing?"started":"full"});return}this.roster.push({...r,name:r.name||"P"+(this.roster.length+1)}),this.lastPing=-1/0}this.lastSeen.set(t.from,a)}else if(n>0&&t.kind==="control"&&this.playing&&t.game===this.gameId)this.lastSeen.set(t.from,a),this.lastInput.set(t.from,a),!this.paused&&this.game.screen==="playing"&&this.game.control(n,At(t.keys));else if(n>0&&t.kind==="leave")return this.dropPeer(t.from),"left";return}if(this.owner&&t.from!==this.owner)return;if(t.kind==="reject"&&t.to===this.me.id){this.status=t.reason==="full"?"full":"started";return}if(t.kind==="leave"&&t.from===this.owner){this.status="closed";return}if(!["lobby","frame"].includes(t.kind)||!Array.isArray(t.roster)||t.roster.length>I)return;let s=t.roster.map(Ye);if(new Set(s.map(n=>n.id)).size!==s.length||s[0]?.id!==t.from||!s.some(n=>n.id===this.me.id)||!Number.isSafeInteger(t.seq)||t.seq<=this.received)return;this.received=t.seq,this.owner=t.from,this.lastHost=a,this.roster=s,t.kind==="lobby"?(this.status="waiting",this.hostPaused=!1,this.paused=!1):((!this.playing||t.game!==this.gameId)&&(this.gameId=t.game,this.loadPlayers()),this.hostPaused=!!t.paused,this.apply(t.world))}catch{}}review(){let e=this.game;this.roster.forEach((i,t)=>{let a=e.players[t];if(this.eliminated.has(t)||this.reviews[t].length!==e.round-1||a.alive&&e.screen==="playing")return;a.alive||this.eliminated.add(t);let s=e.getAliveCount(),n=Math.max(...a.spins),r=e.round===1?ve(e.bridges,a.chosenBridge,s,I):e.round===2?ke(e.zones,a.chosenZone,s,I):Pe(e.machines,n>0?a.spins.indexOf(n):-1,s,I);this.reviews[t].push({round:e.round,items:r.items})})}snapshot(){let e=this.game;return{screen:e.screen,round:e.round,subPhase:e.subPhase,timer:e.timer,subPhaseTimer:e.subPhaseTimer,analisisTimer:e.analisisTimer,worldTime:e.worldTime,bridges:e.bridges,zones:e.zones,machines:e.machines,laserBeams:e.laserBeams,drops:e.drops,floatingTexts:e.floatingTexts,reviews:e.screen==="playing"?null:this.reviews,players:e.players.map(i=>ce.map(t=>i[t]))}}apply(e){let i=this.game;if(!e||![1,2,3].includes(e.round)||!["playing","analisis","gameover"].includes(e.screen)||e.players.length!==I||!e.players.every(a=>Array.isArray(a)&&a.length===ce.length)||![e.bridges,e.zones,e.machines,e.laserBeams,e.drops,e.floatingTexts].every(Array.isArray))return;let t=i.round===e.round&&this.target.length>0;e.reviews&&(this.reviews=e.reviews),i.round!==e.round&&S.roundStart(),this.local.alive&&!e.players[this.index][ce.indexOf("alive")]&&S.eliminationSound(),this.local.crowns<Number(e.players[this.index][ce.indexOf("crowns")])&&S.crownCollect(!0),!this.local.shieldActive&&e.players[this.index][ce.indexOf("shieldActive")]&&S.shieldActivate(),i.round=e.round,i.screen=e.screen,i.subPhase=e.subPhase,i.timer=e.timer,i.subPhaseTimer=e.subPhaseTimer,i.analisisTimer=e.analisisTimer,i.worldTime=e.worldTime,i.bridges=e.bridges,i.zones=e.zones,i.machines=e.machines,i.laserBeams=e.laserBeams,i.drops=e.drops,i.floatingTexts=e.floatingTexts,this.target=e.players.map((a,s)=>{let n=i.players[s];return ce.forEach((r,o)=>{(!t||o>=3)&&Object.assign(n,{[r]:a[o]})}),a.slice(0,3)})}smooth(e){let i=1-Math.exp(-26*e);this.target.forEach(([t,a,s],n)=>{let r=this.game.players[n];r.x+=(t-r.x)*i,r.y+=(a-r.y)*i,r.z+=(s-r.z)*i})}tick(e,i,t){if(this.closed||!this.playing&&this.status!=="waiting")return;let a=this.game;if(!this.cfg.host){if(e-this.lastHost>9500){this.status=this.owner?"offline":"missing";return}if(e-this.lastPing>1300&&(this.send({kind:"hello",player:this.me}),this.lastPing=e),!this.playing)return;this.smooth(i);let s=this.queued;s.moveX=t.moveX,s.moveY=t.moveY,s.jumpPressed||=t.jumpPressed,s.shieldPressed||=t.shieldPressed,s.dashPressed||=t.dashPressed;let n=JSON.stringify(s);e-this.lastSent>=85&&(n!==this.lastControl||e-this.lastSent>350||s.dashPressed||s.shieldPressed||s.jumpPressed)&&(this.send({kind:"control",game:this.gameId,keys:s}),this.lastControl=n,this.lastSent=e,this.queued=K());return}if(!this.playing){e-this.lastPing>850&&(this.roster=this.roster.filter((s,n)=>n===0||e-(this.lastSeen.get(s.id)??-1/0)<7500),this.send({kind:"lobby",roster:this.roster,seq:++this.serial}),this.lastPing=e);return}if(!this.paused&&a.screen!=="gameover"){this.roster.forEach((n,r)=>{r>0&&e-(this.lastInput.get(n.id)??0)>700&&a.control(r,K())}),a.screen==="playing"&&a.setInput(t);let s=Math.max(1,Math.ceil(i/.025));for(let n=0;n<s;n++)a.update(i/s);this.review(),a.finishBotRounds()}this.cfg.room&&e-this.lastSent>=(this.paused||a.screen==="gameover"?650:100)&&(this.send({kind:"frame",seq:++this.serial,game:this.gameId,roster:this.roster,paused:this.paused,world:this.snapshot()}),this.lastSent=e)}};var Pt={"GARISAN PENAMAT":"FINISH","GARISAN MULA":"START",SELAMAT:"SAFE","Laluan Kiri":"Left lane","Laluan Tengah":"Middle lane","Laluan Kanan":"Right lane","Zon Biru":"Blue zone","Zon Merah":"Red zone","Zon Kuning":"Yellow zone","Zon Hijau":"Green zone",AWAS:"CAUTION","PELUANG LASER":"LASER RISK","PUTAR!":"SPIN!","MESIN A":"MACHINE A","MESIN B":"MACHINE B","MESIN C":"MACHINE C","SELAMAT!":"SAFE!","PERISAI AKTIF!":"SHIELD ON!","LAYAK KE PUSINGAN 2!":"ROUND 2 UNLOCKED!","PERISAI SELAMATKAN!":"SHIELD SAVED YOU!","PERISAI TANGKIS LASER!":"LASER BLOCKED!","PERISAI ELAK BOM!":"BOMB BLOCKED!","PENING!":"DIZZY!","+1 MAHKOTA!":"+1 CROWN!","Garisan Tengah":"Centre line"};function Ce(f,e){return e?Pt[f]??f:f}var Ee=class{constructor(e=!1,i=!1,t=!1,a="#2456e6"){this.english=e;this.reduced=i;this.dark=t;this.accent=a}english;reduced;dark;accent;localId="human";small=!1;extension=0;bridge=!1;get stretch(){return 1+this.extension/700}get scaleUp(){return 1+Math.min(.85,this.extension/680)}get trackTop(){return 262+this.extension*.15}get trackEnd(){return 638+this.extension*.78}boardY(e){return this.bridge?e<262?91+(e-91)*(this.trackTop-91)/171:e>638?this.trackEnd+(e-638)*(791+this.extension-this.trackEnd)/153:this.trackTop+(e-262)*(this.trackEnd-this.trackTop)/376:91+(e-91)*this.stretch}worldY(e){let i=438+e+this.extension/2;return this.bridge?i<this.trackTop?91+(i-91)*171/(this.trackTop-91):i>this.trackEnd?638+(i-this.trackEnd)*153/(791+this.extension-this.trackEnd):262+(i-this.trackTop)*376/(this.trackEnd-this.trackTop):91+(i-91)/this.stretch}tr(e){return Ce(e,this.english)}render(e,i,t,a){e.save(),e.clearRect(0,0,t,a);let s=t/1050,n=a/750,r=Math.min(s,n),o=i.screen==="menu"?r*1.04:r,d=0,l=0;if(!this.reduced&&i.shakeTime>0){let h=.38*i.shakeIntensity*Math.min(1,i.shakeTime*3.5);d=(Math.random()-.5)*2*h,l=(Math.random()-.5)*2*h}e.translate(t/2+d,a/2+l),e.scale(o,o),this.extension=o<.72?Math.min(820,Math.max(0,a/o-750)):0,this.bridge=i.round===1,e.translate(-L/2,-438-this.extension/2),this.small=o<.72,i.round===1?this.drawRound1Arena(e,i):i.round===2?this.drawRound2Arena(e,i):this.drawRound3Arena(e,i),this.drawEntitiesDepthSorted(e,i),i.round===2&&(e.save(),e.translate(0,91),e.scale(1,this.stretch),e.translate(0,-91),this.drawRound2Lasers(e,i),e.restore()),this.reduced||this.drawParticles(e,i),this.drawFloatingTexts(e,i),e.restore(),!this.reduced&&i.flashAlpha>.01&&(e.save(),e.globalAlpha=i.flashAlpha*.5,e.fillStyle=i.flashColor,e.fillRect(0,0,t,a),e.restore())}get paper(){return this.dark?"#172743":"#ffffff"}get ink(){return this.dark?"#f2f6ff":"#112348"}get line(){return this.dark?"#3b5173":"#d9e3f4"}get tracks(){return this.dark?["#8db3ff","#61e1bc","#c2a6ff"]:["#255ae7","#008566","#7846d7"]}box(e,i,t,a,s,n,r,o){this.roundRect(e,i,t,a,s,n),e.fillStyle=r,e.fill(),o&&(e.strokeStyle=o,e.lineWidth=1.75,e.stroke())}text(e,i,t,a,s,n=this.ink,r=700){e.font=r+" "+s+'px "Royale Inter",system-ui,sans-serif',e.textAlign="center",e.textBaseline="middle",e.fillStyle=n,e.fillText(i,t,a)}surface(e){e.save(),e.shadowColor=this.dark?"#00000040":"#2747881a",e.shadowBlur=16,e.shadowOffsetY=6,this.box(e,112,91,1016,700+this.extension,32,this.paper,this.line),e.restore()}drawRound1Arena(e,i){this.surface(e),this.bridgeBed(e);let t=this.extension*.15;e.save(),e.translate(0,t*.23);let a=e.createLinearGradient(128,108,1084,178);a.addColorStop(0,this.dark?"#263e75":"#e9f1ff"),a.addColorStop(.5,this.dark?"#233968":"#f6f9ff"),a.addColorStop(1,this.dark?"#2e3f70":"#e5edff"),this.box(e,130,110,980,68,20,a);for(let n=0;n<2;n++)for(let r=0;r<18;r++)for(let o=0;o<4;o++){if((r+o)%2)continue;let d=n?1088-r*14:138+r*14;this.box(e,d,116+o*14,14,14,2,this.accent+(r<5?"38":r<11?"24":"12"))}let s=this.reduced?0:Math.sin(i.worldTime*2.9);this.drawCrownIcon(e,this.english?545:506,143+s*2,25+t*.04);for(let n of[-1,1])this.shine(e,620+n*183,136,9+n*s*2,"#ffc544"),this.shine(e,620+n*197,153,6-n*s,"#ed9e2e");this.text(e,this.english?"Finish":"Penamat",652,144,32+t*.085,this.ink,780),e.restore(),e.save(),e.translate(0,this.trackEnd-638),this.box(e,130,644,980,128+this.extension*.22,20,this.dark?"#203556":"#eef4ff");for(let n=158;n<1096;n+=24)this.box(e,n,652,14,4,2,this.accent+"52");e.restore();for(let n of i.bridges){let r=Math.min(66,this.extension*.18),o={...n,width:n.width+r,x:n.x-r/2+(n.id-1)*r*.32},d=this.tracks[n.id],l=o.x+o.width/2,h=this.tr(n.label).replace("Laluan ","").replace(" lane","");this.box(e,o.x,188+t*.36,o.width,68+t*.59,15,d+"11",d+"3a");let c=this.small&&t>52;if(this.text(e,h,l,this.small?222+t*.65-(c?19:0):208,this.small?35:22,d,760),c){let m=this.english?n.safeCount+" safe \xB7 "+n.bombCount+(n.bombCount===1?" bomb":" bombs"):n.safeCount+" selamat \xB7 "+n.bombCount+" bom";e.fillStyle=this.ink,e.font='580 25px "Royale Inter",system-ui,sans-serif',e.fillText(m,l,244+t*.65,o.width-22)}if(!this.small){let m=this.english?n.safeCount+" safe   \xB7   "+n.bombCount+(n.bombCount===1?" bomb":" bombs"):n.safeCount+" selamat   \xB7   "+n.bombCount+" bom";this.text(e,m,l,236,17,this.ink,580)}this.drawBridge(e,o,i.worldTime)}}shine(e,i,t,a,s){e.save(),e.translate(i,t),e.fillStyle=s,e.beginPath(),e.moveTo(0,-a),e.quadraticCurveTo(a*.12,-a*.12,a,0),e.quadraticCurveTo(a*.12,a*.12,0,a),e.quadraticCurveTo(-a*.12,a*.12,-a,0),e.quadraticCurveTo(-a*.12,-a*.12,0,-a),e.fill(),e.restore()}bridgeBed(e){e.save();let i=e.createLinearGradient(0,this.trackTop,0,this.trackEnd);i.addColorStop(0,this.dark?"#101c36":"#edf4ff"),i.addColorStop(.56,this.dark?"#0e1931":"#dceaff"),i.addColorStop(1,this.dark?"#0c162e":"#edf5ff"),this.box(e,130,this.trackTop+1,980,this.trackEnd-this.trackTop+2,19,i),e.clip(),e.lineWidth=1.2,e.strokeStyle=this.dark?"#a5ceff12":"#638ac324",e.beginPath();for(let t=140;t<1110;t+=32)e.moveTo(t,this.trackTop),e.lineTo(t,this.trackEnd+10);for(let t=this.trackTop+13;t<this.trackEnd+10;t+=32)e.moveTo(130,t),e.lineTo(1110,t);e.stroke();for(let t of this.extension>180?[162,1078]:[180,473,767,1060]){e.strokeStyle=this.dark?"#abc1fc33":"#88a7dc55",e.setLineDash([6,9]),e.lineWidth=2,e.beginPath(),e.moveTo(t,this.trackTop+5),e.lineTo(t,this.trackEnd+7),e.stroke(),e.setLineDash([]);for(let a of[325,449,573].map(s=>this.boardY(s)))this.box(e,t-4,a-4,8,8,4,this.paper,this.dark?"#6f85af":"#a5bee3")}e.restore()}glass(e,i,t,a,s,n,r,o,d=!1){let l=d?22:15,h=e.createLinearGradient(i,t,i+a,t);h.addColorStop(0,n+"cc"),h.addColorStop(.15,n+"95"),h.addColorStop(.77,n+"70"),h.addColorStop(1,n+"c8"),this.box(e,i+1,t+10,a-2,s,l,"#18367616"),this.box(e,i,t+7,a,s,l,h,n+"95");let c=e.createLinearGradient(i,t,i+a*.6,t+s);o?(c.addColorStop(0,n+"88"),c.addColorStop(1,n)):(c.addColorStop(0,this.dark?"#263f63dd":"#ffffffee"),c.addColorStop(.55,this.dark?"#182d50cc":"#ffffff9a"),c.addColorStop(1,this.dark?"#1a294bcc":"#ffffff44")),this.box(e,i,t,a,s,l,c,n+"b0"),e.save(),e.clip();let m=e.createLinearGradient(i,t,i+a,t+s*.7);m.addColorStop(0,n+"0a"),m.addColorStop(.67,n+(d?"0e":"40")),m.addColorStop(1,n+"20"),e.fillStyle=m,e.fillRect(i,t,a,s);let k=(P,T,U)=>{e.globalAlpha=U,e.fillStyle="#fff",e.beginPath(),e.moveTo(i+P*a,t),e.lineTo(i+(P+T)*a,t),e.lineTo(i+(P+T)*a-s*.78,t+s),e.lineTo(i+P*a-s*.78,t+s),e.closePath(),e.fill()},v=(this.dark?.16:.58)*(o?.5:1);k(.36,.24,v),k(.672,.055,v*.86),k(1.48,.17,v*.54),!this.reduced&&r<2.2&&k(r-.15,.12,this.dark?.12:.33),e.globalAlpha=1;let w=e.createLinearGradient(i,t,i,t+s);w.addColorStop(0,"#ffffffed"),w.addColorStop(.58,"#ffffff28"),w.addColorStop(1,"#ffffffaf"),this.roundRect(e,i+2,t+2,a-4,s-4,l-2),e.strokeStyle=w,e.lineWidth=3,e.stroke(),e.lineWidth=2.7,e.lineCap="round",e.strokeStyle="#ffffffdd",e.beginPath(),e.moveTo(i+6,t+22),e.quadraticCurveTo(i+5,t+5,i+21,t+6),e.lineTo(i+28,t+6),e.stroke(),e.restore()}drawBridge(e,i,t){let a=(this.trackEnd-this.trackTop)/i.rowsCount,s=i.width/2,n=(this.dark?["#5288ff","#19bd9b","#976aff"]:["#558eff","#18bc9a","#a276ff"])[i.id];for(let r of i.tiles){let o=i.x+r.col*s+4,d=this.trackEnd-(r.row+1)*a+4,l=s-8,h=a-19;if(r.state==="shattered")continue;let c=r.state==="bomb",m=r.state!=="idle",k=c?"#e9415b":m?"#009469":n,v=(t*2.5+i.id*3.4+r.row*.8-r.col+12)%12,w=Math.min(1,r.flashTimer/(c?1.25:.85));if(e.save(),!this.reduced&&m&&e.translate(0,6*Math.sin(Math.PI*w)*w),this.glass(e,o,d,l,h,k,v,m),!m&&(r.row+r.col+i.id)%3===0){let T=this.reduced?6:6+3*Math.sin(3*t+r.row);this.shine(e,o+l-12,d+13,T,"#ffffff"),this.shine(e,o+l-18,d+22,3,"#ffffffd9")}e.translate(o+l/2,d+h/2);let P=1+(this.scaleUp-1)*.52;if(e.scale(P,P),m&&!this.reduced&&(e.beginPath(),e.arc(0,0,14+34*(1-w),0,Math.PI*2),e.lineWidth=3,e.strokeStyle="rgba(255,255,255,"+w+")",e.stroke()),e.lineCap="round",e.lineJoin="round",c){e.strokeStyle="#ffffff97",e.lineWidth=2;for(let T=0;T<5;T++)e.rotate(Math.PI*2/5),e.beginPath(),e.moveTo(15,3),e.lineTo(28,-5),e.lineTo(32,0),e.lineTo(50,-12),e.moveTo(28,-5),e.lineTo(29,-16),e.stroke()}if(e.beginPath(),r.state==="safe")e.moveTo(-15,0),e.lineTo(-5,11),e.lineTo(16,-12);else if(c)e.moveTo(-10,-10),e.lineTo(10,10),e.moveTo(10,-10),e.lineTo(-10,10);else{for(let T of[-5,6])e.moveTo(-12,T+4),e.lineTo(0,T-5),e.lineTo(12,T+4);e.lineWidth=8,e.strokeStyle="#ffffff75",e.stroke()}e.strokeStyle=m?"#ffffff":this.tracks[i.id]+(this.dark?"e5":"b0"),e.lineWidth=5,e.stroke(),e.restore()}}drawRound2Arena(e,i){this.surface(e);let t=this.dark?["#87baff","#ff8798","#ffce62","#5adebb"]:["#2456e6","#cb334a","#b56705","#008566"],a=i.subPhase==="active"&&i.timer<=3;for(let s of i.zones){let n=t[s.id],r=s.x+s.width/2,o=this.boardY(s.y+s.height/2);this.glass(e,s.x,this.boardY(s.y),s.width,s.height*this.stretch,n,(i.worldTime+s.id*2)%10,s.hitFlash>.05,!0),e.save(),e.translate(r,o);let d=Math.min(this.scaleUp,1.46);e.scale(d,d),e.translate(-r,-o),this.box(e,r-122,o-78,244,156,22,this.paper+"da",n+"58"),this.text(e,this.tr(s.name),r,o-47,28,n,760),this.text(e,s.laserNum+"/"+s.laserDen,r,o+4,50),this.text(e,this.english?"Laser risk":"Peluang laser",r,o+48,22,this.ink,580),e.restore();for(let l of[0,1]){let h=s.x+26+l*(s.width-52);this.box(e,h-9,this.boardY(s.y)+17,18,18,9,a?"#e4445b":n+"70")}}this.text(e,this.english?"LASER ZONES":"ZON LASER",620,this.boardY(125),Math.min(36,22*this.scaleUp),this.accent,750),this.text(e,this.english?"Avoid the centre line":"Elakkan garisan tengah",620,this.boardY(763),Math.min(30,20*this.scaleUp))}drawRound2Lasers(e,i){if(i.subPhase==="active"&&i.timer<=2.5){e.save(),e.setLineDash([10,10]),e.strokeStyle="rgba(255, 46, 99, 0.35)",e.lineWidth=2.5;for(let t of i.zones){let a=t.x+t.width/2,s=t.y+t.height/2;e.beginPath(),e.moveTo(a,j-40),e.lineTo(a,s),e.stroke()}e.restore()}for(let t of i.laserBeams){let a=Math.max(0,t.life/t.maxLife);e.save(),e.lineCap="round",e.strokeStyle=t.color,e.globalAlpha=.38*a,e.lineWidth=t.width*2.8,e.beginPath(),e.moveTo(t.x1,t.y1),e.lineTo(t.x2,t.y2),e.stroke(),e.globalAlpha=.9*a,e.lineWidth=t.width,e.stroke(),e.strokeStyle="#ffffff",e.globalAlpha=a,e.lineWidth=Math.max(2,t.width*.42),e.stroke(),e.restore()}}drawRound3Arena(e,i){this.surface(e),this.box(e,130,this.boardY(150),980,602*this.stretch,26,this.dark?"#203354":"#eff4ff"),this.text(e,this.english?"CROWNS PER SPIN":"MAHKOTA SETIAP PUTARAN",620,this.boardY(122),Math.min(35,21*this.scaleUp),this.accent);for(let t of i.machines){let a=this.tracks[t.id],s=te(t),n=this.scaleUp>1.17,r=n?270:252,o=t.x-r/2,d=this.boardY(167),l=88*this.stretch;this.box(e,o,d,r,l,18,this.paper,this.line),this.text(e,this.tr(t.label),t.x,d+l*.26,n?29:20,a,740),this.text(e,s.crowns+"/"+s.total+"  \xB7  "+Math.round(s.rate*100)+"%",t.x,d+l*.58,n?31:22),this.box(e,o+20,d+l*.82,r-40,6*this.scaleUp,6,this.line),this.box(e,o+20,d+l*.82,(r-40)*s.rate,6*this.scaleUp,6,a),e.save(),e.translate(t.x,this.boardY(t.padY)),e.scale(this.scaleUp,this.scaleUp),e.beginPath(),e.ellipse(0,0,t.padRadius,t.padRadius*.76,0,0,Math.PI*2),e.fillStyle=a+"23",e.fill(),e.lineWidth=3,e.strokeStyle=a,e.stroke(),t.cooldown<=0?this.text(e,this.english?"SPIN":"PUTAR",0,0,20,a):(e.beginPath(),e.arc(0,0,24,-Math.PI/2,Math.PI*(1.5-2*t.cooldown/t.maxCooldown)),e.stroke()),e.restore()}}drawGachaMachine(e,i,t){let a=Math.sin(i.bounceAnim*Math.PI)*.14,s=1+a,n=1-a*.7;e.save(),e.translate(i.x,this.boardY(i.y)),e.scale(s*this.scaleUp,n*this.scaleUp),e.fillStyle="rgba(27, 53, 101, 0.17)",e.beginPath(),e.ellipse(0,48,60,20,0,0,Math.PI*2),e.fill();let r=e.createLinearGradient(-50,-25,50,48);r.addColorStop(0,this.tracks[i.id]),r.addColorStop(1,"#173467"),e.fillStyle=r,this.roundRect(e,-48,-14,96,62,16),e.fill(),e.strokeStyle=i.flashTimer>0?i.flashColor:this.tracks[i.id],e.lineWidth=i.flashTimer>0?5:3.5,e.stroke(),e.fillStyle="#09041c",this.roundRect(e,-24,16,48,22,8),e.fill(),e.strokeStyle="#94a3b8",e.lineWidth=2,e.stroke(),e.fillStyle=this.paper,e.beginPath(),e.arc(0,-40,44,0,Math.PI*2),e.fill();let o=["#facc15","#38bdf8","#f472b6","#a855f7","#34d399","#fb923c"];for(let d=0;d<9;d++){let l=d/9*Math.PI*2+t*.9,h=12+d%3*8,c=Math.cos(l)*h,m=-38+Math.sin(l)*h*.8+(i.bounceAnim>0?-Math.sin(i.bounceAnim*Math.PI)*10:0);e.fillStyle=o[d%o.length],e.beginPath(),e.arc(c,m,8,0,Math.PI*2),e.fill(),e.fillStyle="rgba(255,255,255,0.65)",e.beginPath(),e.arc(c-2.5,m-2.5,2.5,0,Math.PI*2),e.fill()}e.strokeStyle=this.tracks[i.id],e.lineWidth=3.5,e.beginPath(),e.arc(0,-40,44,0,Math.PI*2),e.stroke(),e.strokeStyle="rgba(255, 255, 255, 0.5)",e.lineWidth=4,e.lineCap="round",e.beginPath(),e.arc(0,-40,34,-Math.PI*.82,-Math.PI*.45),e.stroke(),e.fillStyle=this.tracks[i.id],this.roundRect(e,-18,-90,36,12,6),e.fill(),e.restore()}drawGachaDrop(e,i,t){if(e.save(),e.translate(0,this.boardY(i.y)-i.y),i.type==="bomb"){let s=Math.max(0,1-i.fuseTimer/i.maxFuse);e.fillStyle=`rgba(192, 132, 252, ${.14+s*.22})`,e.beginPath(),e.arc(i.x,i.y,78,0,Math.PI*2),e.fill(),e.strokeStyle=s>.7?"#f43f5e":"#c084fc",e.lineWidth=2.5,e.beginPath(),e.arc(i.x,i.y,78,0,Math.PI*2),e.stroke(),e.fillStyle=`rgba(244, 63, 94, ${.25+s*.25})`,e.beginPath(),e.arc(i.x,i.y,78*s,0,Math.PI*2),e.fill(),e.fillStyle="rgba(0, 0, 0, 0.45)",e.beginPath(),e.ellipse(i.x,i.y+4,14,7,0,0,Math.PI*2),e.fill();let n=i.y-i.z,r=1+Math.sin(t*28)*.1;e.translate(i.x,n),e.scale(r,r),e.fillStyle="#1e293b",e.strokeStyle=s>.65?"#fb7185":"#c084fc",e.lineWidth=2.5,e.beginPath(),e.arc(0,0,13,0,Math.PI*2),e.fill(),e.stroke(),e.fillStyle="rgba(255,255,255,0.45)",e.beginPath(),e.arc(-4,-4,3.5,0,Math.PI*2),e.fill(),e.strokeStyle="#fdba74",e.lineWidth=2.5,e.beginPath(),e.moveTo(4,-11),e.quadraticCurveTo(10,-18,14,-15),e.stroke(),e.fillStyle="#fef08a",e.beginPath(),e.arc(14,-15,4+Math.sin(t*40)*1.5,0,Math.PI*2),e.fill()}else{let a=Math.sin(t*7+i.id)*4,s=i.y-i.z-10+a;e.fillStyle="rgba(250, 204, 21, 0.24)",e.beginPath(),e.ellipse(i.x,i.y+2,20,10,0,0,Math.PI*2),e.fill(),this.drawCrownIcon(e,i.x,s,17)}e.restore()}drawEntitiesDepthSorted(e,i){let t=[];if(i.round===3){for(let s of i.machines)t.push({y:s.y+34,draw:()=>this.drawGachaMachine(e,s,i.worldTime)});for(let s of i.drops)s.done||t.push({y:s.y,draw:()=>this.drawGachaDrop(e,s,i.worldTime)})}let a="";if(i.round===3){let s=i.getRound3Ranking();s.length>0&&s[0].crowns>0&&(a=s[0].id)}for(let s of i.players)!s.alive&&s.knockoutAnim<=0||t.push({y:s.id===this.localId?9999:s.y,draw:()=>{e.save(),e.translate(0,this.boardY(s.y)-s.y),this.drawChibiPlayer(e,s,i.worldTime),e.restore()}});t.sort((s,n)=>s.y-n.y);for(let s of t)s.draw();this.drawNames(e,i.players,a)}drawChibiPlayer(e,i,t=0){if(e.save(),this.small){e.translate(i.x,i.y);let v=this.runnerScale(i);e.scale(v,v),e.translate(-i.x,-i.y)}let s=Math.hypot(i.vx,i.vy)>22&&i.alive,n=s&&i.z===0?Math.abs(Math.sin(i.stridePhase))*5:0,r=Math.max(.35,1-i.z/220);if(e.fillStyle="rgba(6, 24, 72, 0.17)",e.beginPath(),e.ellipse(i.x,i.y+11,16*r,8*r,0,0,Math.PI*2),e.fill(),i.id===this.localId&&i.alive){let v=1+Math.sin(t*7)*.08;e.strokeStyle=i.shieldActive?"#07accd":this.accent,e.lineWidth=3,e.beginPath(),e.ellipse(i.x,i.y+10,22*v,11*v,0,0,Math.PI*2),e.stroke()}e.translate(i.x,i.y-i.z-n),!i.alive&&i.knockoutAnim>0&&e.rotate(i.spinAngle);let o=i.squish<1?1+(1-i.squish)*.8:1-(i.squish-1)*.4,d=i.squish;e.scale(o,d),i.facingY<=.35&&(e.fillStyle=i.palette.backpack,e.strokeStyle="#140836",e.lineWidth=2,this.roundRect(e,-10,-14,20,16,6),e.fill(),e.stroke());let l=s?Math.sin(i.stridePhase)*5.5:0;e.fillStyle="#1e293b",e.beginPath(),e.ellipse(-6,8+l*.5,5.5,4.5,0,0,Math.PI*2),e.ellipse(6,8-l*.5,5.5,4.5,0,0,Math.PI*2),e.fill();let h=e.createLinearGradient(-13,-15,13,10);h.addColorStop(0,i.palette.hoodie),h.addColorStop(1,i.palette.hoodieDark),e.fillStyle=h,e.strokeStyle="#140836",e.lineWidth=2.4,this.roundRect(e,-13,-15,26,22,10),e.fill(),e.stroke();let c=s?Math.cos(i.stridePhase)*4:0;e.fillStyle=i.palette.hoodie,e.beginPath(),e.ellipse(-14,-4+c,4.5,6.5,.25,0,Math.PI*2),e.ellipse(14,-4-c,4.5,6.5,-.25,0,Math.PI*2),e.fill(),e.stroke(),e.fillStyle=i.palette.accent,e.fillRect(-7,-7,14,4),e.fillStyle=i.palette.skin,e.strokeStyle="#140836",e.lineWidth=2.4,e.beginPath(),e.arc(0,-24,14.5,0,Math.PI*2),e.fill(),e.stroke();let m=i.facingX*3.5,k=Math.max(-2,i.facingY*2.5);if((i.facingY>-.82||!i.alive||i.stunTimer>0)&&(i.stunTimer>0||!i.alive?(e.strokeStyle="#1e1b4b",e.lineWidth=2.2,[-4.5,4.5].forEach(v=>{e.beginPath(),e.moveTo(v+m-2.5,-24+k-2.5),e.lineTo(v+m+2.5,-24+k+2.5),e.moveTo(v+m+2.5,-24+k-2.5),e.lineTo(v+m-2.5,-24+k+2.5),e.stroke()})):(e.fillStyle="#0f172a",e.beginPath(),e.ellipse(-4.5+m,-23.5+k,2.5,3.2,0,0,Math.PI*2),e.ellipse(4.5+m,-23.5+k,2.5,3.2,0,0,Math.PI*2),e.fill(),e.fillStyle="#ffffff",e.beginPath(),e.arc(-5.2+m,-24.7+k,1.1,0,Math.PI*2),e.arc(3.8+m,-24.7+k,1.1,0,Math.PI*2),e.fill(),e.fillStyle="rgba(244, 114, 182, 0.45)",e.beginPath(),e.ellipse(-8.5+m,-20.5+k,2.4,1.4,0,0,Math.PI*2),e.ellipse(8.5+m,-20.5+k,2.4,1.4,0,0,Math.PI*2),e.fill())),this.drawHeadwear(e,i),i.stunTimer>0)for(let v=0;v<3;v++){let w=t*8+v*Math.PI*2/3;this.drawStar(e,Math.cos(w)*16,-42+Math.sin(w)*5,5,"#facc15")}if(i.shieldActive&&i.alive){let v=1+Math.sin(t*10)*.05;e.save(),e.scale(v,v);let w=e.createRadialGradient(0,-14,6,0,-14,30);w.addColorStop(0,"rgba(56, 189, 248, 0.08)"),w.addColorStop(.7,"rgba(56, 189, 248, 0.34)"),w.addColorStop(1,"rgba(103, 232, 249, 0.78)"),e.fillStyle=w,e.beginPath(),e.arc(0,-14,30,0,Math.PI*2),e.fill(),e.strokeStyle="#67e8f9",e.lineWidth=2.6,e.stroke(),e.strokeStyle="#fef08a",e.lineWidth=3,e.beginPath(),e.arc(0,-14,32,t*4,t*4+1.2),e.stroke(),e.restore()}e.restore()}runnerScale(e){return this.small?(e.isHuman?1.14:1)+Math.min(.49,this.extension*8e-4):1}drawNames(e,i,t){let a=i.filter(l=>l.alive&&l.name),s=a.filter(l=>l.isHuman).length>4,n=l=>l.id===this.localId?2:Number(l.isHuman);a.sort((l,h)=>n(h)-n(l));let r=[],o=a.map(l=>({cx:l.x,cy:this.boardY(l.y)-(l.z+22)*this.runnerScale(l),w:36*this.runnerScale(l),h:42*this.runnerScale(l)})),d=(l,h,c,m,k)=>Math.abs(l.cx-h)*2<l.w+m+3&&Math.abs(l.cy-c)*2<l.h+k+2;e.save();for(let l of a){let h=l.id===this.localId,c=this.small?30:l.isHuman?24:21,m=this.small?23:l.isHuman?16:15,k=l.isHuman?750:630;e.font=k+" "+m+'px "Royale Inter",system-ui,sans-serif';let v=Math.min(l.isHuman?105:86,Math.max(44,e.measureText(l.name).width+14)),w=Math.min(1135-v/2,Math.max(105+v/2,l.x)),P=this.boardY(l.y)-(l.z+46)*this.runnerScale(l)-c/2-3,T=s&&!h?null:Math.max(85,P);for(let F=0;F<(s?3:7);F++){let B=Math.max(83,P-F*(c+3));if(!r.some($=>d($,w,B,v,c))&&(h||!o.some($=>d($,w,B,v,c)))){T=B;break}}if(T===null)continue;r.push({cx:w,cy:T,w:v,h:c}),P-T>10&&(e.strokeStyle=l.isHuman?this.accent:this.ink+"7a",e.lineWidth=1.6,e.beginPath(),e.moveTo(w,T+c/2),e.lineTo(l.x,P+10),e.stroke());let U=h?this.dark?"#2855bd":this.accent:l.isHuman?"#284774":this.paper;this.box(e,w-v/2,T-c/2,v,c,c/2,U,l.isHuman?"#ffffff":this.dark?"#6882ad":"#bbcae0"),l.isHuman&&(e.fillStyle=U,e.beginPath(),e.moveTo(w-6,T+c/2-2),e.lineTo(w,T+c/2+4),e.lineTo(w+6,T+c/2-2),e.fill()),e.textAlign="center",e.textBaseline="middle",e.fillStyle=l.isHuman?"#ffffff":this.ink,e.fillText(l.name,w,T+.5,v-10),l.id===t&&this.drawCrownIcon(e,w,T-c/2-12,12)}e.restore()}drawHeadwear(e,i){let t=i.palette.headwear,a=i.palette.headwearColor;e.save(),e.strokeStyle="#140836",e.lineWidth=2,t==="cap"?(e.fillStyle=a,e.beginPath(),e.arc(0,-27,14.5,Math.PI,Math.PI*2),e.closePath(),e.fill(),e.stroke(),e.fillStyle=i.palette.accent,e.beginPath(),e.ellipse(i.facingX*5,-27,11,3.8,0,0,Math.PI*2),e.fill(),e.stroke()):t==="beanie"?(e.fillStyle=a,e.beginPath(),e.arc(0,-28,14.5,Math.PI*.95,Math.PI*2.05),e.closePath(),e.fill(),e.stroke(),e.fillStyle=i.palette.accent,e.beginPath(),e.arc(0,-43,5,0,Math.PI*2),e.fill(),e.stroke()):t==="headphones"?(e.fillStyle="#312e81",e.beginPath(),e.arc(0,-27,14.5,Math.PI,Math.PI*2),e.fill(),e.strokeStyle=a,e.lineWidth=4,e.beginPath(),e.arc(0,-25,16,Math.PI*1.05,Math.PI*1.95),e.stroke(),e.fillStyle=a,e.strokeStyle="#140836",e.lineWidth=1.8,this.roundRect(e,-18,-29,6,11,3),e.fill(),e.stroke(),this.roundRect(e,12,-29,6,11,3),e.fill(),e.stroke()):t==="visor"?(e.fillStyle="#1e1b4b",e.beginPath(),e.arc(0,-27,14.5,Math.PI,Math.PI*2),e.fill(),e.fillStyle=i.palette.accent,this.roundRect(e,-11,-28,22,6.5,3),e.fill(),e.stroke()):this.drawAnimalHood(e,i),e.restore()}drawAnimalHood(e,i){let{headwear:t,headwearColor:a,accent:s}=i.palette,n="#140836";e.lineJoin="round";let r=(o,d,l,h,c,m=!1)=>{e.fillStyle=c,e.beginPath(),e.ellipse(o,d,l,h,0,0,Math.PI*2),e.fill(),m&&e.stroke()};for(let o of[-1,1])e.save(),e.scale(o,1),t==="cat"?(e.fillStyle=a,e.beginPath(),e.moveTo(4,-39),e.quadraticCurveTo(10,-46,14,-46),e.quadraticCurveTo(16,-44,14,-31),e.closePath(),e.fill(),e.stroke(),e.fillStyle="#fc96c8",e.beginPath(),e.moveTo(8,-39),e.lineTo(12.5,-42.5),e.lineTo(12.5,-34),e.fill()):t==="bunny"?(e.translate(7,-40.5),e.rotate(o*.15+.32),r(0,0,4.2,8,a,!0),r(0,0,1.85,5.5,s)):t==="bear"&&(r(11.5,-38,5.6,5.6,a,!0),r(11.5,-38,3,3,"#6f3826")),e.restore();t==="dino"&&(e.fillStyle=s,e.beginPath(),e.moveTo(-13,-32),e.lineTo(-14,-43),e.lineTo(-6,-39.5),e.quadraticCurveTo(0,-55,6,-39.5),e.lineTo(14,-43),e.lineTo(13,-32),e.fill(),e.stroke()),e.fillStyle=a,e.beginPath(),e.arc(0,-26.5,15,Math.PI,Math.PI*2),e.quadraticCurveTo(15,-21,11,-25),e.bezierCurveTo(8,-29,-8,-29,-11,-25),e.quadraticCurveTo(-15,-21,-15,-26.5),e.fill(),e.stroke(),e.translate(i.facingX*2,0);for(let o of[-1,1])r(o*6.3,-34.3,1.45,1.95,t==="cat"?s:n),t==="cat"?r(o*9.6,-31,2,.75,"#fc96c8"):t==="dino"&&r(o*2.1,-31.2,.95,1.15,"#285322");if(t==="dino"){e.lineWidth=1.4,e.fillStyle="#fff";for(let o of[-10.2,10.2])e.beginPath(),e.moveTo(o-2.6,-27),e.lineTo(o+2.6,-27),e.lineTo(o,-21.6),e.closePath(),e.fill(),e.stroke()}else t==="bear"&&r(0,-32,4.3,3.1,"#ffe4ae"),r(0,-32.4,1.85,1.35,t==="bear"?n:"#ff7d9b")}drawParticles(e,i){for(let t of i.particles){let a=Math.max(0,t.life/t.maxLife),s=this.boardY(t.y)-t.z;if(e.save(),e.globalAlpha=t.alpha*a,t.kind==="smoke")e.fillStyle=t.color,e.beginPath(),e.arc(t.x,s,t.size,0,Math.PI*2),e.fill();else if(t.kind==="star")e.translate(t.x,s),e.rotate(t.rotation),this.drawStar(e,0,0,t.size,t.color);else if(t.kind==="spark")e.fillStyle=t.color,e.beginPath(),e.arc(t.x,s,t.size*a,0,Math.PI*2),e.fill();else if(t.kind==="ring"){let n=t.size*(1-a*.75);e.strokeStyle=t.color,e.lineWidth=6*a,e.beginPath(),e.ellipse(t.x,t.y,n,n*.65,0,0,Math.PI*2),e.stroke()}else t.kind==="confetti"?(e.translate(t.x,s),e.rotate(t.rotation),e.fillStyle=t.color,e.fillRect(-t.size*.5,-t.size*.28,t.size,t.size*.56)):t.kind==="trail"&&(e.fillStyle=t.color,e.beginPath(),e.arc(t.x,s,t.size*a,0,Math.PI*2),e.fill());e.restore()}}drawFloatingTexts(e,i){for(let t of i.floatingTexts){let a=Math.max(0,t.life/t.maxLife),s=a>.82?1+(1-a)*1.4:1;e.save(),e.globalAlpha=Math.min(1,a*1.6),e.translate(t.x,this.boardY(t.y)-t.z),e.scale(t.scale*s,t.scale*s),e.font='900 20px "Royale Inter", system-ui, sans-serif',e.textAlign="center",e.textBaseline="middle",e.lineWidth=5,e.strokeStyle=t.strokeColor,e.strokeText(this.tr(t.text),0,0),e.fillStyle=t.color,e.fillText(this.tr(t.text),0,0),e.restore()}}drawCrownIcon(e,i,t,a){e.save(),e.translate(i,t),e.fillStyle="rgba(250, 204, 21, 0.3)",e.beginPath(),e.arc(0,0,a*1.25,0,Math.PI*2),e.fill();let s=e.createLinearGradient(0,-a,0,a);s.addColorStop(0,"#fef08a"),s.addColorStop(.5,"#facc15"),s.addColorStop(1,"#d97706"),e.fillStyle=s,e.strokeStyle="#cc7312",e.lineWidth=1.6,e.beginPath(),e.moveTo(-a*.85,a*.55),e.lineTo(-a*.95,-a*.4),e.lineTo(-a*.35,a*.05),e.lineTo(0,-a*.72),e.lineTo(a*.35,a*.05),e.lineTo(a*.95,-a*.4),e.lineTo(a*.85,a*.55),e.closePath(),e.fill(),e.stroke(),this.box(e,-.89*a,.44*a,1.78*a,.23*a,a*.1,"#ffdf65","#d9891b");for(let n of[-1,0,1])e.fillStyle="#ffd356",e.beginPath(),e.arc(n*a*.95,(n?-.43:-.77)*a,a*.115,0,Math.PI*2),e.fill();e.fillStyle="#38bdf8",e.beginPath(),e.arc(0,a*.22,a*.16,0,Math.PI*2),e.fill(),e.restore()}drawStar(e,i,t,a,s){let n=a*.46;e.fillStyle=s,e.strokeStyle="#78350f",e.lineWidth=1.5,e.beginPath();for(let r=0;r<10;r++){let o=r%2===0?a:n,d=r*Math.PI/5-Math.PI/2,l=i+Math.cos(d)*o,h=t+Math.sin(d)*o;r===0?e.moveTo(l,h):e.lineTo(l,h)}e.closePath(),e.fill(),e.stroke()}roundRect(e,i,t,a,s,n){let r=Math.min(n,a/2,s/2);e.beginPath(),e.moveTo(i+r,t),e.arcTo(i+a,t,i+a,t+s,r),e.arcTo(i+a,t+s,i,t+s,r),e.arcTo(i,t+s,i,t,r),e.arcTo(i,t,i+a,t,r),e.closePath()}};var lt={urls:"stun:stun.cloudflare.com:3478"},St=/^(?:turn:turn\.cloudflare\.com:(?:(?:3478|443)\?transport=udp|(?:3478|80)\?transport=tcp)|turns:turn\.cloudflare\.com:(?:5349|443)\?transport=tcp)$/,Rt=/^turn:127\.0\.0\.1:\d{1,5}\?transport=udp$/,$e=new Map;function ht(){let f=document.querySelector('meta[name="mathhub-turn"]');if(location.origin==="http://127.0.0.1:54125"&&f?.dataset.policy!=="relay"&&f?.content==="http://127.0.0.1:54130/ice")return"ws://127.0.0.1:54130/pair"}function dt(){let f=document.querySelector('meta[name="mathhub-turn"]');if(!f?.content)return;let e;try{e=new URL(f.content,document.baseURI)}catch{return}let i=["localhost","127.0.0.1"].includes(location.hostname)&&["localhost","127.0.0.1"].includes(e.hostname);if(!i&&e.protocol!=="https:")return;let t=f.dataset.policy==="relay",a,s=0,n=JSON.stringify([e.href,t]);async function r(){let o=new AbortController,d=window.setTimeout(()=>o.abort(),3500);try{let l=await fetch(e,{method:"POST",cache:"no-store",credentials:"omit",redirect:"error",signal:o.signal});if(!l.ok)throw Error("TURN unavailable");let h=await l.json();if(!Array.isArray(h.iceServers)||!Number.isInteger(h.ttl)||h.ttl<120)throw Error("TURN config");let c=[];for(let m of h.iceServers.slice(0,6)){if(!m||typeof m.username!="string"||!m.username||typeof m.credential!="string"||!m.credential)continue;let k=(Array.isArray(m.urls)?m.urls:[m.urls]).filter(v=>typeof v=="string"&&(St.test(v)||i&&Rt.test(v)));k.length&&c.push({urls:k,username:m.username,credential:m.credential})}if(!c.length)throw Error("No TURN servers");return s=Date.now()+(Math.min(3600,h.ttl)-60)*1e3,a={iceServers:t?c:[lt,...c],iceTransportPolicy:t?"relay":"all"}}catch{if(t)throw Error("Relay unavailable");return s=Date.now()+1e4,a={iceServers:[lt]}}finally{clearTimeout(d)}}return()=>{if(a&&Date.now()<s)return Promise.resolve(a);let o=$e.get(n);if(o)return o;let d=r().finally(()=>$e.delete(n));return $e.set(n,d),d}}var Ct=/^[a-f0-9]{24}$/,Ge=128*1024,Et=22e3,It=6e3;async function ct(f,e){await f.setLocalDescription(e?await f.createOffer():await f.createAnswer()),f.iceGatheringState!=="complete"&&await new Promise(t=>{let a=()=>{f.removeEventListener("icegatheringstatechange",s),clearTimeout(r),t()},s=()=>{f.iceGatheringState==="complete"&&a()},n=f.getConfiguration().iceServers?.some(o=>[o.urls].flat().some(d=>d.startsWith("turn:")||d.startsWith("turns:"))),r=window.setTimeout(a,n?4400:2400);f.addEventListener("icegatheringstatechange",s),s()});let i=f.localDescription?.sdp;if(!i||!i.includes("a=candidate:"))throw Error("ICE");if(f.getConfiguration().iceTransportPolicy==="relay"&&!i.includes(" typ relay"))throw Error("TURN");return i}async function Dt(f){let e=new Blob([f]).stream().pipeThrough(new CompressionStream("deflate"));return new Response(e).arrayBuffer()}async function Bt(f){let e=new Blob([f]).stream().pipeThrough(new DecompressionStream("deflate")).getReader(),i=new TextDecoder,t=0,a="";for(;;){let s=await e.read();if(s.done)return a+i.decode();if(t+=s.value.byteLength,t>Ge)throw await e.cancel(),Error("frame too large");a+=i.decode(s.value,{stream:!0})}}var Ie=class{constructor(e,i,t){this.match=e;this.emit=i;this.iceServers=t;this.ice=t?void 0:dt(),this.backup=t?void 0:ht()}match;emit;iceServers;links=new Map;closed=!1;retry=0;lostSignal=!1;packing=!1;revision=0;get host(){return this.match.cfg.host}get me(){return this.match.me.id}get connected(){return[...this.links.values()].filter(e=>e.ready).length}ice;backup;async prepare(e){if(this.ice){let i=await this.ice();this.active(e)&&e.pc?.setConfiguration(i)}return this.active(e)}start(){if(typeof RTCPeerConnection!="function"&&!this.backup){this.match.status="rtc";return}this.host||this.offer()}signal(e){queueMicrotask(()=>{this.closed||this.emit(JSON.stringify(e))})}async offer(){let e=this.backup?crypto.randomUUID().replaceAll("-",""):void 0,i;try{if(typeof RTCPeerConnection!="function")return this.switchToSocket("",e);if(i=this.create("",e),!await this.prepare(i))return;let t={kind:"offer",from:this.me,pair:e,inflate:typeof DecompressionStream=="function",sdp:await ct(i.pc,!0)};if(!this.active(i))return;this.signal(t),this.retry=window.setTimeout(()=>{i&&this.active(i)&&!i.id&&this.signal(t)},this.ice?8500:4100)}catch{(!i||this.active(i))&&this.switchToSocket("",e)}}active(e){return!this.closed&&this.links.get(this.host?e.id:"")===e}switchToSocket(e,i,t=!1){if(this.closed)return;let a=this.links.get(this.host?e:"");if(!this.backup||!i||a&&a.pair!==i){this.host||this.fail("rtc");return}if(!(a&&!a.pc)){a&&this.remove(a,!0),clearTimeout(this.retry);try{let s=this.create(e,i,!0);s.inflate=a?.inflate??t,this.host?(s.answer={kind:"answer",from:this.me,to:e,socket:!0,pair:i},this.signal(s.answer)):this.signal({kind:"offer",from:this.me,socket:!0,pair:i,inflate:typeof DecompressionStream=="function"})}catch{this.host?this.match.dropPeer(e):this.fail("rtc")}}}create(e,i,t=!1){let a=t?null:new RTCPeerConnection({iceServers:this.iceServers??[{urls:"stun:stun.cloudflare.com:3478"}]}),s=a?a.createDataChannel("royale-v2",{negotiated:!0,id:0}):new WebSocket(this.backup),n={id:e,pc:a,channel:s,pair:i,ready:!1,inflate:!1,alarm:0,decoding:Promise.resolve()};this.links.set(this.host?e:"",n);let r=t&&this.match.roster.some(l=>l.id===e);n.alarm=window.setTimeout(()=>{!this.active(n)||n.ready||(this.host?this.remove(n):r?this.fail("closed"):this.fail(n.id?"rtc":this.lostSignal?"offline":"missing"))},r?It:this.ice?Et:15e3),s.binaryType="arraybuffer";let o=()=>{this.active(n)&&(clearTimeout(n.alarm),n.ready=!0,this.host||(clearTimeout(this.retry),this.match.connected()))};s.onopen=()=>{t?s.send((this.host?"0":"1")+i):o()},s.onmessage=({data:l})=>{if(this.active(n)){if(t&&!n.ready){l==="paired"&&o();return}if(this.host){typeof l=="string"&&l.length<=1024&&this.match.receive(l,n.id)==="left"&&this.remove(n,!0);return}(typeof l=="string"?l.length<=Ge:l instanceof ArrayBuffer&&l.byteLength<=Ge)&&(n.decoding=n.decoding.then(async()=>{let h=typeof l=="string"?l:await Bt(l);this.active(n)&&this.match.receive(h,n.id)}).catch(()=>{}))}};let d=()=>{if(this.active(n)){if(a&&n.pair&&n.id&&(this.match.playing||this.match.status==="waiting")){n.ready=!1,window.setTimeout(()=>{this.active(n)&&(this.match.status==="closed"||this.host&&!this.match.roster.some(l=>l.id===n.id)?this.remove(n):this.switchToSocket(n.id,n.pair))},500);return}this.host?this.remove(n):t&&!n.id&&s.readyState===3?this.fail(this.lostSignal?"offline":"missing"):this.fail(n.ready||this.match.roster.length>0?"closed":"rtc")}};return a&&(a.onconnectionstatechange=()=>{this.active(n)&&(a.connectionState==="failed"&&i?this.switchToSocket(n.id,i):a.connectionState==="failed"||a.connectionState==="closed"?d():a.connectionState==="disconnected"&&i&&n.ready&&window.setTimeout(()=>{this.active(n)&&a.connectionState==="disconnected"&&this.switchToSocket(n.id,i)},1200))}),s.onclose=d,s.onerror=d,n}async receive(e){if(this.closed||e.length>=24e3)return;let i;try{i=JSON.parse(e)}catch{return}if(!i||typeof i.from!="string"||!Ct.test(i.from)||i.from===this.me)return;if(!this.host){let r=this.links.get("");if(!r||i.to!==this.me||r.id&&r.id!==i.from)return;if(i.kind==="answer"&&i.socket&&r.pair&&i.pair===r.pair){r.id=i.from,r.pc&&this.switchToSocket(r.id,r.pair);return}if(r.id)return;if(i.kind==="reject"){this.fail(i.reason==="full"||i.reason==="started"?i.reason:"rtc");return}if(!r.pc||i.kind!=="answer"||typeof i.sdp!="string")return;r.id=i.from,clearTimeout(this.retry);try{await r.pc.setRemoteDescription({type:"answer",sdp:i.sdp}),r.pair&&i.pair===r.pair&&window.setTimeout(()=>{this.active(r)&&!r.ready&&this.switchToSocket(r.id,r.pair)},5e3)}catch{this.active(r)&&this.switchToSocket(r.id,r.pair)}return}if(i.kind!=="offer"||i.to!=null||!i.socket&&typeof i.sdp!="string")return;let t=this.backup&&typeof i.pair=="string"&&/^[a-f0-9]{32}$/.test(i.pair)?i.pair:void 0,a=this.links.get(i.from);if(a){if(i.socket&&a.pc&&t&&t===a.pair)return this.switchToSocket(i.from,t);!a.ready&&a.answer&&this.signal(a.answer);return}let s=r=>this.signal({kind:"reject",from:this.me,to:i.from,reason:r});if(this.match.playing)return s("started");if(this.links.size>=I-1)return s("full");if(i.socket||typeof RTCPeerConnection!="function")return t?this.switchToSocket(i.from,t,i.inflate===!0):s("rtc");let n;try{if(n=this.create(i.from,t),!await this.prepare(n))return;n.inflate=i.inflate===!0,await n.pc.setRemoteDescription({type:"offer",sdp:i.sdp});let r=await ct(n.pc,!1);if(!this.active(n))return;n.answer={kind:"answer",from:this.me,to:i.from,sdp:r,pair:t},this.signal(n.answer)}catch{if(n&&!this.active(n))return;if(t)return this.switchToSocket(i.from,t,i.inflate===!0);n&&this.remove(n),s("rtc")}}signalError(){this.lostSignal=!0,this.host&&!this.connected&&!this.match.playing&&this.match.offline()}send(e,i,t){if(this.closed)return;let a=[...this.links.values()].filter(o=>o.ready&&(!t||o.id===t));if(!a.length)return;let s=i==="frame",n=(o,d)=>{if(!(!this.active(o)||o.channel.readyState!=="open"&&o.channel.readyState!==1)&&!(s&&o.channel.bufferedAmount>16384))try{o.channel.send(d)}catch{this.host?this.remove(o):this.fail("closed")}};if(!s||typeof CompressionStream!="function"||!a.some(o=>o.inflate)){s||this.revision++,a.forEach(o=>n(o,e));return}if(this.packing)return;this.packing=!0;let r=this.revision;Dt(e).catch(()=>e).then(o=>{r===this.revision&&a.forEach(d=>n(d,d.inflate?o:e))}).finally(()=>{this.packing=!1})}remove(e,i=!1){clearTimeout(e.alarm),this.links.delete(this.host?e.id:""),this.host&&!i&&this.match.dropPeer(e.id),e.channel.onmessage=e.channel.onopen=e.channel.onerror=e.channel.onclose=null,e.pc&&(e.pc.onconnectionstatechange=null),e.channel.close(),e.pc?.close()}fail(e){this.closed||((this.match.status==="waiting"||this.match.playing)&&(this.match.status=e),this.close())}close(){this.closed=!0,clearTimeout(this.retry);for(let e of[...this.links.values()])this.remove(e)}};var Lt={qr:"M3 3h6v6H3z M15 3h6v6h-6z M3 15h6v6H3z M14 14h3v3h-3z M21 14v3 M14 21h3 M21 21h.1",pause:"M8 5v14M16 5v14",sound:"M3 9h4l5-4v14l-5-4H3z M16 8q4 4 0 8M19 5q7 7 0 14",mute:"M3 9h4l5-4v14l-5-4H3z M16 9l6 6m0-6-6 6",dash:"M5 5l7 7-7 7m8-14 7 7-7 7",jump:"M5 11l7-7 7 7m-7-7v15M5 20h14",shield:"M12 2l9 4v5q-1 8-9 11-8-3-9-11V6z M8 12l3 3 5-6",clock:"M12 3a9 9 0 1 0 .01 0 M12 7v5l3 2",people:"M9 4a4 4 0 1 0 .1 0M2 20q0-6 7-6t7 6M16 4q6 3 0 7m2 4q4 0 4 5",crown:"M3 6l5 4 4-7 4 7 5-4-2 12H5z M6 21h12",replay:"M3 11a9 9 0 1 1 3 8M3 4v7h7",back:"M10 5l-7 7 7 7M3 12h18"},H=f=>`<svg width="22" height="22" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2.2" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true"><path d="${Lt[f]}"/></svg>`,Y=f=>String(f).replaceAll("&","&amp;").replaceAll("<","&lt;").replaceAll(">","&gt;").replaceAll('"',"&quot;"),O=(f,e,i="")=>`<button data-act="${f}" class="${i}">${e}</button>`,Nt=`<svg aria-hidden="true" viewBox="0 0 50 48">
  <path fill="#ffbf19" stroke="#9c4907" stroke-width="4" stroke-linejoin="round" d="M25 3 32 17 48 19 36 30 39 45 25 38 11 45 14 30 2 19 18 17Z"/>
  <path fill="#fff5a1" d="M25 3 25 26 18 17 2 19 14 30 25 26 32 17Z"/>
  <path fill="#ff9014" d="M25 26 48 19 36 30 39 45 25 38 11 45Z"/>
  <path fill="#ffda32" d="M25 26 36 30 39 45Z"/>
  <path fill="none" stroke="#ffed80" stroke-width="2" stroke-linejoin="round" d="M25 3 32 17 48 19 36 30 39 45 25 38 11 45 14 30 2 19 18 17Z"/>
</svg>`,fe=(f,e)=>{f.dataset.last!==e&&(f.innerHTML=e,f.dataset.last=e)},_t=["KeyW","KeyA","KeyS","KeyD","ArrowUp","ArrowLeft","ArrowDown","ArrowRight"],je={Space:"dash",ShiftLeft:"jump",ShiftRight:"jump",KeyJ:"jump",KeyE:"shield"},Ke=class extends HTMLElement{root=this.attachShadow({mode:"open"});cfg;match;room;painter;canvas;ctx;listener;frame=0;previous=0;lastHUD=-1/0;lastDialog="";dialogMode="";qrOpen=!1;qrStatus="idle";qrUntil=0;qrSvg="";keys=new Set;joy={x:0,y:0};pointer=-1;target;controls=K();dim={w:0,h:0,dpr:0};get el(){return e=>this.root.querySelector(e)}t=(e,i)=>this.cfg.english?i:e;connectedCallback(){if(this.frame||!this.hasAttribute("config"))return;this.cfg=JSON.parse(this.getAttribute("config"));let{english:e,reduce:i,sound:t,dark:a,contrast:s,accent:n}=this.cfg;this.listener=new AbortController;let{signal:r}=this.listener;this.lang=e?"en":"ms",this.toggleAttribute("dark",a),this.toggleAttribute("contrast",!!s),this.toggleAttribute("reduce",!!i),this.style.setProperty("--accent",n),S.setMuted(!t),this.painter=new Ee(e,i,a,n),this.match=new Re(this.cfg,(l,h,c)=>this.room?.send(l,h,c),this.getAttribute("peer-id")??void 0),this.cfg.room&&(this.room=new Ie(this.match,l=>this.dispatchEvent(new CustomEvent("royale-signal-out",{detail:l}))),this.addEventListener("royale-signal-in",l=>{this.room?.receive(l.detail)},{signal:r}),this.addEventListener("royale-signal-error",()=>this.room?.signalError(),{signal:r}),this.room.start()),this.addEventListener("royale-qr-ready",l=>{if(this.qrStatus!=="pending")return;let h=l.detail;if(!/^[a-f0-9]{32}\.\d{13}$/.test(h)){this.qrStatus="failed";return}let c=new URL(document.baseURI);c.search="",c.hash="/royale?invite="+h;let m=Qe(0,"M");m.addData(c.href),m.make(),this.qrSvg=m.createSvgTag({scalable:!0}),this.qrUntil=Number(h.split(".")[1]),this.qrStatus="ready"},{signal:r});let o=this.t;this.root.innerHTML=`<style>${We}</style>
      <main>
        <header>
          <div class="logo"><img src="assets/assets/art/logo.png" alt="" width="36" height="36"><strong>Math<span>HUB</span></strong></div>
          <div class="game-name">Zon Peluang Royale</div><div class="spacer"></div>
          <span id="alive"></span><b id="time"></b>
          <button class="square" id="audio" data-act="sound"></button>
          <button class="square" aria-label="${o("Menu permainan","Game menu")}" data-act="pause">${H("pause")}</button>
        </header>
        <section class="mission paper">
          <div class="titles"><small id="round"></small><strong id="title"></strong></div>
          <div id="steps"><i></i><i></i><i></i></div>
          <p id="guide"></p>
          <div id="leaders"></div>
        </section>
        <aside class="probability paper"><h3 id="subject"></h3><div id="odds"></div></aside>
        <canvas aria-label="Zon Peluang Royale"></canvas>
        <footer>
          <div class="move paper">
            <div id="stick" aria-label="${o("Kayu bedik","Joystick")}"><i></i></div>
            <div class="keys"><b>${o("Gerak","Move")}</b><span>W A S D</span><span>\u2190 \u2191 \u2193 \u2192</span></div>
          </div>
          <div class="skills paper"><h3>${o("Tindakan","Actions")}</h3>
            ${O("shield",H("shield")+"<span>"+o("Perisai","Shield")+'</span><kbd id="charge"></kbd>',"skill")}
            ${O("jump",H("jump")+"<span>"+o("Lompat","Jump")+"</span><kbd>Shift</kbd>","skill")}
            ${O("dash",H("dash")+"<span>"+o("Pecut","Dash")+'</span><kbd id="boost"></kbd>',"skill")}
          </div>
        </footer>
      </main>
      <div id="shade" hidden><article role="dialog" aria-modal="true" tabindex="-1"></article></div>`,this.canvas=this.el("canvas"),this.ctx=this.canvas.getContext("2d"),this.root.addEventListener("click",l=>{let h=l.target.closest("[data-act]")?.dataset.act;h&&this.action(h)},{signal:r}),window.addEventListener("keydown",this.key,{signal:r,capture:!0}),window.addEventListener("keyup",this.key,{signal:r,capture:!0});let d=()=>{this.reset(),!this.cfg.room&&this.canPlay()&&(this.match.paused=!0)};window.addEventListener("blur",d,{signal:r}),document.addEventListener("visibilitychange",()=>{document.hidden&&(d(),this.cfg.room&&this.cfg.host&&this.match.playing&&(this.match.paused=!0))},{signal:r});for(let l of[this.el("#stick"),this.canvas])l.addEventListener("pointerdown",h=>{!this.canPlay()||this.pointer>=0||(l.setPointerCapture(h.pointerId),this.pointer=h.pointerId,this.move(h))},{signal:r}),l.addEventListener("pointermove",this.move,{signal:r}),l.addEventListener("lostpointercapture",h=>{h.pointerId===this.pointer&&this.release()},{signal:r});if(this.cfg.room){let l=setInterval(()=>{document.hidden&&(this.cfg.host||this.room?.connected)&&this.match.tick(performance.now(),0,K())},1e3);r.addEventListener("abort",()=>clearInterval(l))}this.audioLabel(),this.previous=performance.now(),this.frame=requestAnimationFrame(this.tick)}disconnectedCallback(){this.closeInvite(),cancelAnimationFrame(this.frame),this.frame=0,this.listener?.abort(),this.match?.leave(),this.room?.close(),this.room=void 0,S.dispose()}audioLabel(){let e=S.isMuted(),i=this.el("#audio");i.innerHTML=H(e?"mute":"sound"),i.setAttribute("aria-label",e?this.t("Hidupkan bunyi","Turn sound on"):this.t("Matikan bunyi","Mute"))}canPlay(){let e=this.match;return e.playing&&e.game.screen==="playing"&&!e.stopped&&!e.watching}release(){this.joy={x:0,y:0},this.pointer=-1,this.el("#stick i").style.transform="",this.target=void 0}reset(){this.keys.clear(),this.release(),this.controls=K()}move=e=>{if(this.pointer!==e.pointerId||!this.canPlay())return;let i=e.currentTarget.getBoundingClientRect(),t=e.clientX-i.left-i.width/2,a=e.clientY-i.top-i.height/2;if(e.currentTarget===this.canvas){let s=Math.min(i.width/1050,i.height/750);this.target={x:620+t/s,y:this.painter.worldY(a/s)}}else{let s=i.width*.32,n=Math.max(s,Math.hypot(t,a));this.joy={x:t/n,y:a/n},this.el("#stick i").style.transform=`translate(${this.joy.x*s}px,${this.joy.y*s}px)`}};key=e=>{if(e.metaKey||e.ctrlKey||e.altKey)return;let i=e.type==="keydown";if(e.code==="Escape"||e.code==="KeyP"){i&&!e.repeat&&this.action(this.qrOpen?"qr-back":"pause"),e.preventDefault(),e.stopImmediatePropagation();return}i||this.keys.delete(e.code),!(!this.canPlay()||!_t.includes(e.code)&&!je[e.code])&&(e.preventDefault(),e.stopImmediatePropagation(),i&&(this.keys.add(e.code),!e.repeat&&je[e.code]&&this.action(je[e.code])))};closeInvite(){this.qrStatus!=="idle"&&this.dispatchEvent(new Event("royale-qr-close")),this.qrOpen=!1,this.qrStatus="idle",this.qrSvg=""}action(e){let i=this.match;e==="exit"?(this.closeInvite(),i.leave(),this.dispatchEvent(new Event("royale-exit"))):e==="qr"&&this.cfg.host&&this.cfg.room&&i.status==="waiting"?(this.qrOpen=!0,this.qrStatus!=="ready"&&this.qrStatus!=="pending"&&(this.qrStatus="pending",this.dispatchEvent(new Event("royale-qr-open"))),this.el("article").scrollTop=0):e==="qr-back"?(this.qrOpen=!1,this.el("article").scrollTop=0):e==="copy"?navigator.clipboard?.writeText(this.cfg.room).then(()=>{let t=this.el("[data-act=copy]");t&&(t.textContent=this.t("Disalin","Copied"))}).catch(()=>this.el("code")?.focus()):e==="sound"?(S.toggleMute(),this.audioLabel()):e==="start"?(this.closeInvite(),this.reset(),i.start()):e==="lobby"?(this.reset(),i.lobby()):e==="next"&&this.cfg.host&&!this.cfg.room?i.game.skipAnalisis():e==="pause"&&i.playing&&i.game.screen!=="gameover"&&!i.waitingForHost?(this.reset(),i.paused=!i.paused):this.canPlay()&&(e==="dash"&&(this.controls.dashPressed=!0),e==="jump"&&(this.controls.jumpPressed=!0),e==="shield"&&(this.controls.shieldPressed=!0)),this.lastHUD=-1/0}tick=e=>{let i=this.match,t=i.game,a=Math.max(0,Math.min(.16,(e-this.previous)/1e3));if(this.previous=e,this.canPlay()){let n=(d,l)=>Number(this.keys.has(d)||this.keys.has(l)),r=this.joy.x+n("KeyD","ArrowRight")-n("KeyA","ArrowLeft"),o=this.joy.y+n("KeyS","ArrowDown")-n("KeyW","ArrowUp");if(this.target){let d=this.target.x-i.local.x,l=this.target.y-i.local.y,h=Math.max(70,Math.hypot(d,l));r=d/h,o=l/h}this.controls.moveX=r,this.controls.moveY=o}(this.cfg.host||this.room?.connected)&&i.tick(e,a,this.controls),this.controls=K();let s=i.playing?i.waitingForHost?"hold":i.paused?"pause":t.screen:i.status;if((e-this.lastHUD>75||this.dialogMode!==s)&&(this.lastHUD=e,i.playing&&s!=="gameover"&&this.hud(),this.dialog(s)),i.playing){let n=this.canvas.clientWidth,r=this.canvas.clientHeight,o=Math.min(2,window.devicePixelRatio||1),d=n!==this.dim.w||r!==this.dim.h||o!==this.dim.dpr;if(d){this.dim={w:n,h:r,dpr:o};let l=700*Math.min(n/1050,r/750),h=Math.max(16,Math.min((r-l)/2,(r-560)/2));this.style.setProperty("--board-inset",h+"px"),this.canvas.width=Math.round(n*o),this.canvas.height=Math.round(r*o),this.ctx.setTransform(o,0,0,o,0,0)}n&&r&&(d||s==="playing")&&(this.painter.localId=i.local.id,this.painter.render(this.ctx,t,n,r))}this.frame=requestAnimationFrame(this.tick)};get roundName(){let e=this.t;return["",e("Jambatan Bom","Bomb Bridge"),e("Zon Laser","Laser Zones"),e("Gacha Royale","Royale Gacha")][this.match.game.round]}hud(){let e=this.match,i=e.game,t=e.local,a=this.t,s=i.subPhase==="intro",n=window.matchMedia("(max-width:600px) and (orientation:portrait)").matches;this.el("#round").textContent=n?i.round+"/3":a("Pusingan ","Round ")+i.round+" / 3",this.el("#title").textContent=this.roundName,this.el("#subject").textContent=["",a("Peluang selamat","Chance of safety"),a("Risiko laser","Laser risk"),a("Mahkota / Putaran","Crowns / Spins")][i.round],this.el("#steps").className="step"+i.round,fe(this.el("#alive"),H("people")+i.getAliveCount()+"<small>/20</small>");let r=this.el("#time");r.classList.toggle("urgent",i.timer<=5),fe(r,H("clock")+Math.ceil(i.timer)+"s");let o=this.canvas.clientWidth<540,d=e.watching?a("Anda tersingkir. Tonton kawan anda.","Eliminated. Watch your friends play."):i.subPhase==="resolving"?i.round===2?a("Laser sedang mengimbas\u2026","Scanning for lasers\u2026"):a("Pusingan tamat","Round complete"):i.round===1?t.finishedRound1?a("Anda berjaya menyeberang!","You made it across!"):o?a("Lari ke laluan paling selamat.","Take the safest lane."):a("Bandingkan pecahan. Lari ke atas melalui laluan paling selamat.","Compare the fractions. Run up the safest lane."):i.round===2?o?a("Cari risiko laser terendah.","Find the lowest laser risk."):a("Pilih risiko laser terendah. P(selamat) = 1 \u2212 P(laser).","Choose the lowest laser risk. P(safe) = 1 \u2212 P(laser)."):o?a("Pijak pad untuk kutip mahkota.","Stand on a pad to win crowns."):a("Berdiri di atas pad. Kumpulkan mahkota terbanyak!","Stand on a pad. Collect the most crowns!"),l=a("Sedia ","Ready ")+Math.ceil(i.subPhaseTimer),h=e.watching?a("Menonton","Watching"):i.subPhase==="resolving"?a("Masa tamat","Time up"):s?l:i.round===1?t.finishedRound1?a("Berjaya!","Qualified!"):a("Cari laluan selamat","Find the safest lane"):i.round===2?a("Risiko terendah","Lowest risk"):a("Pijak pad","Stand on a pad");this.el("#guide").textContent=n?h:(s?l+"   \xB7   ":"")+d;let c=(w,P,T)=>`<div class="lane lane-${i.round}-${T}"><i></i><span>${Y(w)}</span> <b>${Y(P)}</b></div>`,m=this.el("#odds");i.round===1&&fe(m,i.bridges.map((w,P)=>c([a("Kiri","Left"),a("Tengah","Middle"),a("Kanan","Right")][P],w.safeCount+"/"+w.totalCount,P)).join("")),i.round===2&&fe(m,i.zones.map((w,P)=>c([a("Biru","Blue"),a("Merah","Red"),a("Kuning","Yellow"),a("Hijau","Green")][P],w.laserNum+"/"+w.laserDen,P)).join("")),i.round===3&&fe(m,i.machines.map((w,P)=>{let T=te(w);return c(a("Mesin ","Machine ")+["A","B","C"][P],T.crowns+"/"+T.total,P)}).join(""));let k=this.el("#leaders");k.hidden=i.round!==3,i.round===3&&fe(k,H("crown")+"<b>"+a("Anda ","You ")+Number(t.crowns)+"</b>"+i.getRound3Ranking().slice(0,3).map((w,P)=>`<span>${P+1}. ${Y(w.name)} \xB7 ${Number(w.crowns)}</span>`).join(""));let v=this.el("[data-act=shield]");v.disabled=s||!this.canPlay()||!t.shieldCharges,v.classList.toggle("active",t.shieldActive),this.el("#charge").textContent=t.shieldActive?Math.ceil(t.shieldTimer)+"s":t.shieldCharges?"E \xB7 1":"0",this.el("[data-act=dash]").disabled=s||!this.canPlay()||t.dashCooldown>0,this.el("#boost").textContent=t.dashCooldown>0?t.dashCooldown.toFixed(1)+"s":a("Ruang","Space"),this.el("[data-act=jump]").disabled=!this.canPlay()}awards(e){let i=this.match,t=this.t,a=i.game.getFinalRanking(),s=a.indexOf(i.local)+1,n=a[0].alive,r=k=>`<img alt="" src="assets/assets/art/royale_${G.indexOf(k.palette)}.png">`,o=k=>`<span class="score">${H("crown")}${Number(k.crowns)}</span>`,d=a.slice(0,3).map((k,v)=>`<div class="place place-${v+1}">
        <div class="runner">${v===0&&n?H("crown"):""}${r(k)}</div>
        <div class="step"><b>${v+1}</b><bdi${k.name.length>7?' class="long"':""}>${Y(k.name)}</bdi>${o(k)}</div>
      </div>`).join(""),l=a.map((k,v)=>{let w=k===i.local,P=w?t("Anda","You"):k.isHuman?t("Rakan","Friend"):"AI",T=w&&k.name===P?"":P;return`<li${w?' aria-current="true"':""}>
        <b>${v+1}</b>${r(k)}<bdi>${Y(k.name)}</bdi><span class="tag">${T}</span>${o(k)}
      </li>`}).join(""),h=n?t("Juara Royale","Royale Champion"):t("Kedudukan akhir","Final standings"),c=`<section class="board">
        <h2>${t("Papan kedudukan","Leaderboard")}<span>${t("Mahkota","Crowns")}</span></h2>
        <ol tabindex="0" aria-label="${t("Kedudukan semua pemain","All player rankings")}">${l}</ol>
      </section>`;return{stage:`<div class="ceremony">
          <div class="stars" aria-hidden="true">${Nt.repeat(3)}</div>
          <h1 id="award-title"><span>${h}</span></h1>
          <div class="podium">${d}</div>
        </div>
        <div class="personal">
          <div><strong>${s===1&&n?t("Anda juara!","You won!"):t("Kedudukan anda","Your place")}</strong>
          <span>#${s} <em>/ ${a.length}</em></span></div>
          <p>${Y(e)}</p>
        </div>`,board:c}}dialog(e){let i=this.match,t=i.game,a=this.t,s=!!this.cfg.room,n=this.cfg.host,r=this.el("#shade"),o=this.el("article");if(e!==this.dialogMode&&(e!=="waiting"&&this.closeInvite(),this.reset(),this.dialogMode=e,this.lastDialog="",r.classList.toggle("results",e==="gameover"),e==="gameover"?o.setAttribute("aria-labelledby","award-title"):o.removeAttribute("aria-labelledby"),r.hidden=e==="playing",this.el("main").inert=!r.hidden,this.el("main").style.visibility=i.playing?"visible":"hidden",r.hidden||(o.scrollTop=0)),r.hidden||e==="gameover"&&this.lastDialog)return;let d=O("exit",(e==="gameover"?H("back"):"")+a("Kembali ke lobi","Back to lobby")),l=(v,w)=>`<small>${Y(v)}</small><h1>${Y(w)}</h1>`,h=v=>"<nav>"+v+"</nav>",c="";if(this.qrStatus==="ready"&&Date.now()>=this.qrUntil&&(this.qrSvg="",this.qrStatus="expired"),e==="waiting"&&this.qrOpen)c=l("Zon Peluang Royale",a("Imbas untuk sertai bilik","Scan to join the room")),this.qrStatus==="ready"?c+=`<div class="qr" role="img" aria-label="${a("Kod QR bilik","Room QR code")}">${this.qrSvg}</div>
          <div class="qr-time">${H("clock")}${a("Baki masa","Time left")} <b id="qr-time" role="timer"></b></div>
          <p>${a("Kod QR sah selama 2 minit.","This QR code is valid for 2 minutes.")}</p>`:this.qrStatus==="pending"?c+='<p role="status">'+a("Menjana kod QR\u2026","Generating QR code\u2026")+"</p>":c+='<p role="status">'+(this.qrStatus==="expired"?a("Kod QR sudah tamat tempoh.","This QR code has expired."):a("Kod QR gagal dijana. Cuba lagi.","Could not create the QR code. Try again."))+"</p>",c+=h(O("qr-back",a("Kembali ke bilik","Back to room"))+(this.qrStatus==="expired"||this.qrStatus==="failed"?O("qr",a("Jana semula","Regenerate"),"primary"):""));else if(e==="waiting")c=l("Zon Peluang Royale",a("Bilik kawan","Friends room"))+`<div class="code"><div><small>${a("Kod bilik","Room code")}</small><code tabindex="0">${Y(this.cfg.room)}</code></div>
        <div class="share">${O("copy",a("Salin","Copy"))}${n?O("qr",H("qr")+(this.qrStatus==="ready"?a("Lihat kod QR","Show QR code"):a("Jana kod QR","Generate QR code"))):""}</div></div>`,i.roster.length?(c+=`<h3>${a("Pemain","Players")} \xB7 ${i.roster.length}/${I}</h3>`,c+='<div class="roster" tabindex="0">'+i.roster.map((v,w)=>`<div class="person"><img width="48" height="48" alt="" src="assets/assets/art/royale_${v.palette}.png"><strong>${Y(v.name)}</strong><span>${w===0?a("Hos","Host"):v.id===i.me.id?a("Anda","You"):a("Sedia","Ready")}</span></div>`).join("")+"</div>",c+="<p>"+(n?i.roster.length===I?a("Bilik penuh. Semua pemain ialah rakan.","Room full. All players are human."):i.roster.length>1?a("AI akan mengisi tempat kosong.","AI will fill the empty slots."):a("Kongsi kod ini dengan kawan. Perlu sekurang-kurangnya dua pemain.","Share this code with a friend. At least two players are needed."):a("Menunggu hos memulakan permainan\u2026","Waiting for the host to start\u2026"))+"</p>"):c+="<p>"+a("Mencari bilik\u2026","Finding room\u2026")+"</p>",c+=h(d+(n&&i.roster.length>1?O("start",a("Mula permainan","Start match"),"primary"):""));else if(e==="hold"||e==="pause")c=l(this.roundName,e==="hold"?a("Hos menjeda permainan","Paused by host"):s&&!n?a("Permainan masih berjalan","Match still running"):a("Permainan dijeda","Game paused"))+"<p>"+a("Gerak dengan anak panah, WASD atau kayu bedik. Tekan Ruang untuk memecut dan Shift untuk melompat.","Move with the arrow keys, WASD or the joystick. Press Space to dash and Shift to jump.")+"</p><p>"+a("Tekan E untuk mengaktifkan perisai sekali setiap permainan. Perisai bertahan 10 saat atau sehingga terkena satu serangan.","Press E once per game for a shield. It lasts 10 seconds or until it blocks one hit.")+"</p>"+(s&&n?"<p>"+a("Jika hos keluar, bilik akan ditutup.","Leaving as host closes the room.")+"</p>":"")+h(d+(e==="hold"?"":O("pause",a("Teruskan","Resume"),"primary")));else if(e==="gameover"||e==="analisis"){let v=e==="gameover",w=i.local,P=i.reviews[i.index],T=P.at(-1),U="";if(v){let F=P.filter(p=>p.items.some(b=>b.isBest&&b.isPlayerChoice)).length,B=w.alive?a("Mahkota dikumpul","Crowns collected")+" \xB7 "+w.crowns:w.eliminationReason.startsWith("Terkena bom")?a("Terkena bom di jambatan.","You hit a bomb on the bridge."):w.eliminationReason.startsWith("Terkena laser")?a("Terkena laser.","You were hit by a laser."):a("Masa tamat sebelum anda sampai ke penamat.","Time ran out before you reached the finish."),$=this.awards(B);U=$.board,c='<div class="result-body"><section class="result-left">'+$.stage,T&&(c+=`<details><summary>${a("Analisis","Review")} \xB7 ${a("Pilihan terbaik","Optimal choices")} ${F}/${P.length}</summary>`)}else c=l(a("Analisis pusingan ","Round review ")+t.round,i.watching?a("Mod penonton","Spectator mode"):this.roundName);if(T&&(v||T.round===t.round)){let F=T.round===3;c+="<h3>"+["",a("Peluang selamat setiap langkah","Chance of safety per step"),a("Peluang selamat daripada laser","Chance of avoiding the laser"),a("Kekerapan mahkota","Observed crown frequency")][T.round]+"</h3>",c+=T.items.map(B=>{let $=Math.min(100,Math.max(0,Number(B.percent))),p=this.cfg.english?B.formula.replace("Selamat","Safe").replace("Eksperimen","Observed"):B.formula,b=F?" \xB7 "+a("Teori ","Theory ")+Math.round(t.machines[T.items.indexOf(B)].trueCrownProb*100)+"%":"";return`<div class="stat"><div><strong>${Y(Ce(B.label,this.cfg.english))}</strong>${B.isBest?" \u2605":""}${B.isPlayerChoice?a(" \xB7 Anda"," \xB7 You"):""}</div>
            <b>${Math.round($*10)/10}%</b><div class="bar"><i style="width:${$}%"></i></div><span>${Y(p+b)}</span></div>`}).join(""),c+='<p class="note">'+["",a("\u2605 Bandingkan pecahan, bukan bilangan petak selamat sahaja.","\u2605 Compare the fractions to find the safest lane."),a("\u2605 Pilih risiko laser terendah untuk peluang selamat tertinggi.","\u2605 The lowest laser risk gives the highest chance of safety."),a("\u2605 Peluang teori tertinggi. Rekod putaran boleh berbeza daripada teori.","\u2605 Highest theoretical chance. Observed frequencies may differ.")][T.round]+"</p>"}v?(T&&(c+="</details>"),c+="</section>"+U+"</div>",c+=h(d+(s?n?O("lobby",a("Kembali ke bilik","Back to room"),"primary"):"":O("start",H("replay")+a("Main lagi","Play again"),"primary")))):c+=h(s?"<b>"+a("Seterusnya","Next")+' \xB7 <span id="count"></span></b>':O("next",a("Teruskan","Continue")+' \xB7 <span id="count"></span>',"primary"))}else{let v=e==="rtc"?a("Tak dapat masuk ke bilik. Cuba lagi.","Could not join the room. Try again."):e==="missing"?a("Kod bilik tidak ditemui","Room code not found"):e==="started"?a("Permainan sudah bermula","Game already started"):e==="full"?a("Bilik sudah penuh","Room is full"):e==="closed"?a("Hos telah menutup bilik","The host closed the room"):a("Sambungan terputus","Connection lost");c=l("Zon Peluang Royale",v)+h(d)}if(this.lastDialog!==c){let v=o.querySelector(".roster")?.scrollTop??0;o.innerHTML=c;let w=o.querySelector(".roster");w&&(w.scrollTop=v),this.lastDialog=c,o.focus({preventScroll:!0})}let m=this.el("#count");m&&(m.textContent=Math.ceil(t.analisisTimer)+"s");let k=this.el("#qr-time");if(k){let v=Math.max(0,Math.ceil((this.qrUntil-Date.now())/1e3)),w=Math.floor(v/60)+":"+String(v%60).padStart(2,"0");k.textContent!==w&&(k.textContent=w)}}};customElements.get("mathhub-royale")||(new FontFace("Royale Inter",'url("assets/assets/fonts/Inter.ttf")',{weight:"100 900"}).load().then(e=>document.fonts.add(e)).catch(()=>{}),customElements.define("mathhub-royale",Ke));})();
