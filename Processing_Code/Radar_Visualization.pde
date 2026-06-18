import processing.serial.*;

Serial myPort;

int angle = 0;
int distance = 0;

float smoothDist = 0;

// Target system
PVector lockedTarget = null;
int lockLife = 0;

ArrayList<PVector> targets = new ArrayList<PVector>();
ArrayList<Integer> life = new ArrayList<Integer>();

void setup() {
  size(900, 600);
  myPort = new Serial(this, "COM8", 9600);
  myPort.bufferUntil('\n');
}

void draw() {
  background(0);

  translate(width/2, height);

  drawGrid();
  drawSweep();
  drawTargets();
  drawCurrentObject();
  drawLock();
  drawText();
}

// 🟢 GRID
void drawGrid() {
  stroke(0, 255, 0, 80);
  noFill();

  for (int r = 100; r <= 400; r += 100) {
    arc(0, 0, r*2, r*2, PI, TWO_PI);
  }

  for (int a = 0; a <= 180; a += 30) {
    float x = 400 * cos(radians(a));
    float y = -400 * sin(radians(a));
    line(0, 0, x, y);
  }
}

// 🟢 SWEEP
void drawSweep() {
  noStroke();

  for (int i = 0; i < 25; i++) {
    float alpha = map(i, 0, 25, 10, 180);
    fill(0, 255, 0, alpha);

    float a1 = radians(angle - i);
    float a2 = radians(angle - i - 2);

    arc(0, 0, 800, 800, -a2, -a1);
  }
}

// 🔴 CURRENT OBJECT
void drawCurrentObject() {
  if (distance > 0 && distance < 100) {
    smoothDist = 0.7 * smoothDist + 0.3 * distance;

    float scaled = map(smoothDist, 0, 100, 0, 400);

    float x = scaled * cos(radians(angle));
    float y = -scaled * sin(radians(angle));

    // Save target
    targets.add(new PVector(x, y));
    life.add(255);

    // 🔥 AUTO LOCK LOGIC
    if (lockedTarget == null || distance < 20) {
      lockedTarget = new PVector(x, y);
      lockLife = 255;
    }

    fill(255, 0, 0);
    ellipse(x, y, 12, 12);
  }
}

// 🎯 TARGET MEMORY
void drawTargets() {
  for (int i = targets.size()-1; i >= 0; i--) {
    PVector t = targets.get(i);
    int l = life.get(i);

    fill(255, 0, 0, l);
    ellipse(t.x, t.y, 8, 8);

    l -= 4;
    life.set(i, l);

    if (l <= 0) {
      targets.remove(i);
      life.remove(i);
    }
  }
}

// 🎯 LOCKED TARGET (highlight)
void drawLock() {
  if (lockedTarget != null) {
    stroke(255, 0, 0);
    noFill();
    ellipse(lockedTarget.x, lockedTarget.y, 30, 30);

    lockLife -= 2;

    if (lockLife <= 0) {
      lockedTarget = null;
    }
  }
}

// 📝 TEXT
void drawText() {
  fill(0, 255, 0);
  textSize(18);

  text("Angle: " + angle + "°", -420, -20);
  text("Distance: " + distance + " cm", -420, -50);

  if (lockedTarget != null) {
    fill(255, 0, 0);
    text("TARGET LOCKED", -420, -80);
  }
}

// 📡 SERIAL
void serialEvent(Serial myPort) {
  String data = myPort.readStringUntil('\n');

  if (data != null) {
    data = trim(data);
    String[] values = split(data, ',');

    if (values.length == 2) {
      angle = int(values[0]);
      distance = int(values[1]);
    }
  }
}
