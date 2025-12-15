class Manpo {
  constructor() {
    this.handler = null;
  }

  async requestMotionPermission() {
    if (
      typeof DeviceMotionEvent !== 'undefined' &&
      typeof DeviceMotionEvent.requestPermission === 'function'
    ) {
      return await DeviceMotionEvent.requestPermission();
    }
    return 'granted';
  }

  startMotion(callback) {
    this.handler = (e) => {
      const ax = e.accelerationIncludingGravity.x || 0;
      const ay = e.accelerationIncludingGravity.y || 0;
      const az = e.accelerationIncludingGravity.z || 0;
      const t = Date.now();
      callback(ax, ay, az, t);
    };
    window.addEventListener('devicemotion', this.handler);
  }

  stopMotion() {
    if (this.handler) {
      window.removeEventListener('devicemotion', this.handler);
      this.handler = null;
    }
  }
}

window.Manpo = Manpo