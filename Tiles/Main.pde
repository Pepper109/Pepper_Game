import java.util.HashSet;
import java.util.HashMap;
import java.util.List;
import java.util.ArrayList;

HashSet<Integer> aliveCond = new HashSet<>();
HashSet<Integer> birthCond = new HashSet<>();
HashSet<Ship> ships = new HashSet<>();
HashSet<Projectile> projectiles = new HashSet<>();
HashSet<Projectile> projectilesToRemove = new HashSet<>();
HashSet<Player> players = new HashSet<>();
HashMap<Integer, Float> tileDistribution = new HashMap<>();
HashMap<Integer, Tile> tiles = new HashMap<>();
boolean simStart = true;
PImage energy, ice, rock, beam, mining, missile;
int tileYCount, tileXCount, frameCount = 0, updateInterval = 20, numTileType = 4;
float tileSize;
PFont font;                           // STEP 1 Declare PFont variable
Ship player1Ship = new Ship(new PVector(200,200));
Player player1 = new Player(player1Ship);
Ship player2Ship = new Ship(new PVector(800,400));
Player player2 = new Player(player2Ship);
int mineEnergyCost = 200;
int mineMetalCost = 200;
int missileEnergyCost = 300;
int missileMetalCost = 300;
int warpCost = 0;
PVector targetLocation = player1Ship.position.copy();

void setup() {
  size(1200, 800);
  font = createFont("Arial",16,true); // STEP 2 Create Font
  tileSize = width/30.0;
  tileYCount = (int)floor(height/tileSize);
  tileXCount = (int)floor(width/tileSize);


  aliveCond.add(2);
  aliveCond.add(3);
  aliveCond.add(444);
  birthCond.add(3);
  ships.add(player1Ship);
  players.add(player1);
  ships.add(player2Ship);
  players.add(player2);
  
  tileDistribution.put(0, 0.3);
  tileDistribution.put(1, 0.3);
  tileDistribution.put(2, 0.3);
  tileDistribution.put(3, 0.1);


  for (int i = 0; i < tileXCount; i++) {
    for (int j = 0; j < tileYCount; j++) {
      tiles.put(getKey(i,j), new Tile(tileSize, i, j, generateTileType(tileDistribution)));
    }
  }
  energy = loadImage("lightning1.png");
  ice = loadImage("ice1.png");
  rock = loadImage("rock1.png");
  beam = loadImage("teleport1.png");
  mining = loadImage("mining1.png");
  missile = loadImage("missile.png");
  print("done setup");
  
}

void draw() {
  background(111);
  frameCount++;
  for (Tile c : tiles.values()) {
      if (frameCount % updateInterval == 0 && simStart == true){
        c.updateAlive();
  }
  }
  for (Tile c : tiles.values()) {
  if (frameCount % updateInterval == 0 && simStart == true){
    c.alive = c.aliveNext;
  }
  c.updateVisibility();
  c.display();
  if (c.modifier == 1){
    if (c.tileType == 0){
        player1.energy += 1;
    }
    if (c.tileType == 1){
        player1.water += 1;
    }
    if (c.tileType == 2){
        player1.metal += 1;
    }
  }
  if (c.modifier == 2){
    if (c.tileType == 0){
        player2.energy += 1;
    }
    if (c.tileType == 1){
        player2.water += 1;
    }
    if (c.tileType == 2){
        player2.metal += 1;
    }
  }
}


  for (Player p : players){
    if (frameCount % 10 == 0){
      p.energy -= (int) p.ship.velocity.copy().mag();
      p.updateShipSpeed();
      p.water -= 2;
      if (p.ship.hitpoints < p.ship.maxhitpoints && p.water > 10){
        p.ship.hitpoints += 1;
        p.water -= 10;
      }
    }
    p.ship.moveTO(p.ship.targetLocation);
  }

  for (Ship s : ships){
    s.display();
    s.hp_display();
  }
  for (Projectile p : projectiles){
    p.display();
    p.updateTarget();
    p.moveTO(p.target);
    p.lifetime -= 1;
    if (p.lifetime <= 0){
      p.alive = false;
    }
    if (p.position == p.target){
      p.alive = false;
    }
    if (p.alive == false){
      projectilesToRemove.add(p);
    }
  }
  projectiles.removeAll(projectilesToRemove);
  projectilesToRemove.clear();

  textFont(font,16);                 
  fill(10,255,255);                         
  text("Water: " + player1.water,10,120);   
  text("Energy: " + player1.energy,10,100);
  text("Metal: " + player1.metal,10,80);
  text("Mine Cost: "  + mineMetalCost + " Metal, " + mineEnergyCost + " Energy", 10, 40);
  text("missile Cost: " + missileMetalCost + " Metal, " + missileEnergyCost + " Energy", 10, 20);
   
  text("Water: " + player2.water,10,200);   
  text("Energy: " + player2.energy,10,180);
  text("Metal: " + player2.metal,10,160);

  circle(400,400, 20);


}

void mousePressed() {
  print("pressed!");
  print(tileSize);
  //Tile c = getTile(new PVector(mouseX, mouseY));
  //c.modifier = 1;
}


int getKey(int n, int m){
    return (m+n)*(m+n+1)/2+m;
}

Tile getTile(PVector pos){
    //print ((int)floor(x/tileSize));
    return tiles.get(getKey((int)floor(pos.x/tileSize), (int)floor(pos.y/tileSize)));
}

PVector getPosition(Tile t){
  return new PVector(t.gridX*tileSize+tileSize/2, t.gridY*tileSize+tileSize/2);
}

boolean spaceTriggered = false;
boolean xTriggered = false;
boolean cTriggered = false;
boolean wTriggered = false;
boolean aTriggered = false;
boolean sTriggered = false;
boolean dTriggered = false;
boolean upTriggered = false;
boolean leftTriggered = false;
boolean downTriggered = false;
boolean rightTriggered = false;
boolean oneTriggered = false;
boolean twoTriggered = false;

void keyPressed(){
    if (key == ' ' && spaceTriggered == false){
      if (player1.energy >= missileEnergyCost && player1.metal >= missileMetalCost){
      projectiles.add(new Missile(player1Ship.position.copy(), player2Ship.position.copy(), player1Ship.velocity.copy().mult(0.33), player2Ship));
      player1.energy -= missileEnergyCost;
      player1.metal -= missileMetalCost;
      spaceTriggered = true;
      print("projectile created");
    }
    }

    if (key == 'x' && xTriggered == false){
      if (player1.energy >= warpCost){
        Tile warpTarget = getTile(player1.ship.position).getNearestTileOfTypeWithinDistance(3,5);
        if (warpTarget != null){
        player1.energy -= warpCost;
        player1.ship.position = getPosition(warpTarget);
        warpTarget.tileType = 4;
        }
        xTriggered = true;
      }
    }

    if (key == 'c' && cTriggered == false){
      Tile c = getTile(player1Ship.position);
      if (player1.energy >= mineEnergyCost && player1.metal >= mineMetalCost && c.modifier == 0){
        c.modifier = 1;
        player1.energy -= mineEnergyCost;
        player1.metal -= mineMetalCost;
        mineEnergyCost = (int) (mineEnergyCost*1.1);
        mineMetalCost = (int)(mineMetalCost*1.1);
        cTriggered = true;
      }
    }

    if (key == '1' && oneTriggered == false){
      if (player2.energy >= missileEnergyCost && player2.metal >= missileMetalCost){
      projectiles.add(new Missile(player2Ship.position.copy(), player1Ship.position.copy(), player2Ship.velocity.copy().mult(0.33), player1Ship));
      player2.energy -= missileEnergyCost;
      player2.metal -= missileMetalCost;
      oneTriggered = true;
    }
  }

    if (key == '2' && twoTriggered == false){
      Tile c = getTile(player2Ship.position);
      if (player2.energy >= mineEnergyCost && player2.metal >= mineMetalCost && c.modifier == 0){
        c.modifier = 2;
        player2.energy -= mineEnergyCost;
        player2.metal -= mineMetalCost;
        mineEnergyCost = (int) (mineEnergyCost*1.1);
        mineMetalCost = (int)(mineMetalCost*1.1);
      twoTriggered = true;
    }
  }


    
    if (key == 'w' && wTriggered == false){
      player1Ship.targetLocation.add(new PVector(0, -10000));
      wTriggered = true;
    }
    if (key == 'a' && aTriggered == false){
      player1Ship.targetLocation.add(new PVector(-10000, 0));
      aTriggered = true;
    }
    if (key == 's' && sTriggered == false){
      player1Ship.targetLocation.add(new PVector(0, 10000));
      sTriggered = true;
    }
    if (key == 'd' && dTriggered == false){
      player1Ship.targetLocation.add(new PVector(10000, 0));
      dTriggered = true;
    }


    if (keyCode == UP && upTriggered == false){
      player2Ship.targetLocation.add(new PVector(0, -10000));
      upTriggered = true;
    }
    if (keyCode == LEFT && leftTriggered == false){
      player2Ship.targetLocation.add(new PVector(-10000, 0));
      leftTriggered = true;
    }
    if (keyCode == DOWN && downTriggered == false){
      player2Ship.targetLocation.add(new PVector(0, 10000));
      downTriggered = true;
    }
    if (keyCode == RIGHT && rightTriggered == false){
      player2Ship.targetLocation.add(new PVector(10000, 0));
      rightTriggered = true;
    }
}

void keyReleased() {
    if (key == ' '){
      spaceTriggered = false;
    }
    if (key == 'x'){
      xTriggered = false;
    }
    if (key == 'c'){
      cTriggered = false;
    }
    if (key == 'w'){
      wTriggered = false;
      player1Ship.targetLocation.sub(new PVector(0, -10000));
    }
    if (key == 'a'){
      aTriggered = false;
      player1Ship.targetLocation.sub(new PVector(-10000, 0));
    }
    if (key == 's'){
      sTriggered = false;
      player1Ship.targetLocation.sub(new PVector(0, 10000));
    }
    if (key == 'd'){
      dTriggered = false;
      player1Ship.targetLocation.sub(new PVector(10000, 0));
    }
    if (wTriggered == false && aTriggered == false && sTriggered == false && dTriggered == false){
      player1Ship.targetLocation = player1Ship.position.copy().add(player1Ship.velocity.copy());
    }


    if (keyCode == UP){
      upTriggered = false;
      player2Ship.targetLocation.sub(new PVector(0, -10000));
    }
    if (keyCode == LEFT){
      leftTriggered = false;
      player2Ship.targetLocation.sub(new PVector(-10000, 0));
    }
    if (keyCode == DOWN){
      downTriggered = false;
      player2Ship.targetLocation.sub(new PVector(0, 10000));
    }
    if (keyCode == RIGHT){
      rightTriggered = false;
      player2Ship.targetLocation.sub(new PVector(10000, 0));
    }
    if (upTriggered == false && leftTriggered == false && downTriggered == false && rightTriggered == false){
      player2Ship.targetLocation = player2Ship.position.copy().add(player2Ship.velocity.copy());
    }

    if (key == '1'){
      oneTriggered = false;
    }

    if (key == '2'){
      twoTriggered = false;
    }
}






int generateTileType(HashMap<Integer, Float> tileDistribution){
  float rand = (float) Math.random();
  int ret = 0;
  float check = 0;
  for (int i=0; i<numTileType; i++){
    check += tileDistribution.get(i);
    if (rand > check){
      ret +=1;
  }
  }
  return ret;
}
 //randomizes tiles according to a given distribution that adds up to 1

int getTaxiDistance(int x1, int y1, int x2, int y2){
  return Math.abs(x1-x2)+Math.abs(y1-y2);
}

Ship getPlayer1Ship(){
  return player1Ship;
}

float angleBetween(PVector v1, PVector v2) {
  float a = atan2(v2.y, v2.x) - atan2(v1.y, v1.x);
  if (a < 0) a += TWO_PI;
  return a;
}

// float angleBetween(float x1, float y1, float x2, float y2) {

//     float dot = x1 * x2 + y1 * y2;
//     float det = x1 * y2 - y1 * x2;

//     float angle = (float)Math.atan2(det, dot); // (-pi, pi]

//     if (angle < 0) {
//         angle += 2.0f * (float)Math.PI;
//     }

//     return angle; // [0, 2pi)
// }

// float angleVector(float x, float y){
//   return angleBetweeen(x,y,1,0);
// }

// float[] rotate(float x, float y, float theta) {
//     float cos = (float)Math.cos(theta);
//     float sin = (float)Math.sin(theta);

//     float xr = x * cos - y * sin;
//     float yr = x * sin + y * cos;

//     return new float[]{xr, yr};
// }

// float norm(float x, float y) {
//     return (float)Math.sqrt(x * x + y * y);
// }

// float distance(float x1, float y1, float x2, float y2){
//   return norm(x1-x2, y1-y2);
// }