import React from "react";
import { Composition, registerRoot } from "remotion";
import { Short, TOTAL, FPS } from "./Video";
registerRoot(() => React.createElement(Composition, { id: "Short", component: Short, durationInFrames: TOTAL, fps: FPS, width: 1080, height: 1920 }));
