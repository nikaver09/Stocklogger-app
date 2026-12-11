/** Runs only while visible and while a frame is needed (camera/stock motion). */
export function createRenderScheduler(
  render: (time: number) => boolean,
  fps: number,
  frames = {
    request: (callback: FrameRequestCallback) => window.requestAnimationFrame(callback),
    cancel: (id: number) => window.cancelAnimationFrame(id),
  },
) {
  let frame = 0;
  let dirty = false;
  let visible = true;
  let rendering = false;
  let previous = -Infinity;
  const interval = 1000 / fps;

  function schedule() {
    if (visible && dirty && !frame && !rendering) frame = frames.request(tick);
  }
  function tick(time: number) {
    frame = 0;
    if (!visible) return;
    if (time - previous + 0.5 < interval) {
      schedule();
      return;
    }
    dirty = false;
    rendering = true;
    let moving = false;
    try {
      moving = render(time);
    } finally {
      rendering = false;
    }
    previous = time;
    dirty ||= moving;
    schedule();
  }
  return {
    request() {
      dirty = true;
      schedule();
    },
    setVisible(value: boolean) {
      visible = value;
      if (!value) {
        frames.cancel(frame);
        frame = 0;
      } else {
        previous = -Infinity;
        this.request();
      }
    },
    dispose() {
      visible = false;
      frames.cancel(frame);
      frame = 0;
    },
  };
}

export function rackPixelRatio(deviceRatio: number, mobile: boolean) {
  return Math.min(Math.max(deviceRatio || 1, 1), mobile ? 1.25 : 2);
}
