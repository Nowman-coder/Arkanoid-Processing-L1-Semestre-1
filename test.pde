import processing.sound.*;
SoundFile intro;
SoundFile mur;
SoundFile raquette;
SoundFile letsgo;
SoundFile gameover;
SoundFile brique;

//On initialise la taille de la fenêtre, puis la couleur de l'arrière plan en bleu marine.
void setup() {
  size(960,630);
  background(0,60,130);  
  initBalleEtRaquette();  
  initBriques();
  intro = new SoundFile(this, "intro.mp3");
  mur = new SoundFile(this, "mur.mp3");
  raquette = new SoundFile(this, "raquette.mp3");
  letsgo = new SoundFile(this, "letsgo.mp3");
  gameover = new SoundFile(this, "gameover.mp3");
  brique = new SoundFile(this, "brique.mp3");
  intro.play();   
}

void draw() {   
  if(etat == GO) {
    deplaceBalle(); 
    if(nbBriques == 0) {      
      rebondBoss(); 
      if(scoreBoss == 10) {
        presenceCage = false;
        etat = WIN;
      }
    }     
    rebondBriques();
    miseAJourBalle();    
    rebondMurs();  
    rebondRaquette();   
  }  
  affichejeu();  
  if(etat == INIT) {
    afficheEcran();      
  }
  if(etat == OVER) {
    PFont fonte = createFont("joystix.ttf", 20);
    textFont(fonte);
    textSize(50);
    fill(255);
    text("GAME OVER",170,400);
    noFill();  
  }  
  if(etat == WIN) {
    PFont fonte = createFont("joystix.ttf", 20);
    textFont(fonte);
    textSize(50);
    fill(255);
    text("WIN !",285,350);
    noFill();  
  }
}  

void affichejeu() {
  pavage();
  cartouche();
  boss();  
  if(etat == GO) {    
    afficheRaquette();
    afficheBalle();    
    afficheBriques();    
  }  
  cadre();  
}

int score = 0;
int vies = 3;
int scoreBoss = 0;
boolean presenceCage = true;

String formatScore(int score) {
  String s = nf(score, 6);
  return s;   
}

void cartouche() {
//Pour que la cartouche noire prochainement dessinée ne soit pas entourée par le cadre gris dessiné
//précedemment, nous faisons d'abord appel à la fonction noStroke() avant de mettre en forme le
//rectangle noir.
  noStroke();
  fill(0);
  rect(710,0,360,630);  
//On crée la variable "img" à laquelle on assigne l'image du titre Arkanoid, que l'on viendra donc 
//afficher tout en haut du cartouche.
  PImage arkanoid = loadImage("arkanoid.png" ) ;
  image(arkanoid, 710, 0) ;
//Afin d'afficher les textes du cartouche, nous initialisons d'abord la taille ( 25 ), la police ( joystix.ttf ), 
//et enfin la couleur des mots ( rouge pour ceux de "1UP", et blanc pour tous les autres ). 
  textSize(25);
  PFont fonte;
  fonte = createFont("joystix.ttf", 20); 
  textFont(fonte);
  fill(255,0,0);
  text("1UP",810,100);
  fill(255,255,255);
  text("HIGH SCORE",755,200);
  text("VIES",800,350);
  text(formatScore(score),785,125);
  text(formatScore(highScore),785,225);
  text(vies,825,375);
  text("COPYRIGHT",770,550);
  text("N. ETTAYYACHE",735,570);
  text("@ 2022",790,590);
}

void boss() {
  pushMatrix();
  translate(255,100);
  scale(0.5);
//[Corps]
//On dessine d'abord les bras, puis le buste du personnage, le tout en couleur bleu marine...
  noFill();
  stroke(0);
  strokeWeight(1.5);
  fill(34,66,124);
  ellipse(220,235,40,20);
  ellipse(280,235,40,20);
  ellipse(250,235,50,80);
  fill(255,255,0);
//...puis l'on dessine trois petits cercles colorés en jaune, afin de représenter les boutons de son uniforme. 
  stroke(0);
  ellipse(250,240,10,10);
  ellipse(250,252,8,8);
  ellipse(250,262,6,6);
  noStroke();
//[Tête du personnage]
//Nous dessinons d'abord un grand cercle qui constituera la tête du personnage, colorée en beige, puis un 
//chapeau noir, et enfin un losange vert clair au dessus de ce dernier, accompagné du nom "Héros" servant à
//le désigner dans le jeu.
  fill(249,228,183);
  stroke(0);
  ellipse(250,200,70,75);
  fill(0);
  triangle(210,175,250,140,290,175);
  fill(0,235,0);
  textSize(13);
  text("Héros",249,110);
  quad(250,120,260,135,250,150,240,135);
//On dessine deux traits noirs représentant les sourcils du personnage
  line(228,180,240,176);
  line(260,176,272,180);
//puis ses lunettes,
  line(247,195,252,195);
  line(215,195,222,195);
  line(278,195,285,195);
  noFill();
  ellipse(235,195,25,27);
  ellipse(265,195,25,27);
//pour ensuite arriver aux yeux, à commencer par les globes oculaires ( en blanc ),
  noStroke();
  fill(255,255,255);
  ellipse(235,195,20,20);
  ellipse(265,195,20,20);
//les iris vertes, avec des cercles légèrement plus petits,  
  fill(0,255,255);
  ellipse(235,195,12,12);
  ellipse(265,195,12,12);
//et enfin les pupilles noires, encore plus petites.
  fill(0);
  ellipse(236,195,5,5);
  ellipse(265,195,5,5);
//Pour finir, nous avons donc la bouche, constituée de deux traits noirs inclinés vers le bas dans des 
//directions opposées, mais reliés au centre.
  stroke(0);
  line(260,224,250,221);
  line(250,221,240,224);
//On la variable "img" à laquelle on assigne l'image de la cage, qui viendra se placer devant
//le personnage.
  if(presenceCage == true) {
    PImage cage = loadImage("cage.png" );
    image(cage, 0, 0);
  }
  popMatrix();
}

//Nous initialisons les variables de la raquette
int raquetteX;
int raquetteY;
final int raquetteL = 100;
final int raquetteH = 20;
final int minX = 80;
final int maxX = 630;
final int minY = 620;
final int centreX = 355;
//Puis les variable de la balle  
final int balleD = 10;
final int balleVitesse = 10;
float newBalleX;
float newBalleY;
float balleX; 
float balleY; 
float balleVx;
float balleVy;
float angle = random(5*QUARTER_PI,7*QUARTER_PI);


void initBalleEtRaquette() {  
  raquetteX = 90;
  raquetteY = height-40;
  balleX = 90; 
  balleY = 580; 
  balleVx = balleVitesse*cos(angle);
  balleVy = balleVitesse*sin(angle);
}  

void mouseMoved() {
  raquetteX = constrain(mouseX,minX,maxX);
}  

void afficheRaquette() {  
  rectMode(CENTER);  
  noStroke(); 
  fill(255,255,255);
  rect(raquetteX,raquetteY,raquetteL,raquetteH,5.5);
  rectMode(CORNER);    
}  

void afficheBalle() {
  stroke(0);
  fill(255,255,255);
  ellipse(balleX,balleY,10,10);  
}  

void deplaceBalle() {
  newBalleX = balleX + balleVx;
  newBalleY = balleY + balleVy;
}

void miseAJourBalle() {
  balleX = newBalleX;
  balleY = newBalleY;
}

void rebondMurs() {
  if(balleX > (width-285)) {    
    balleVx *= -1;
    mur.play();
  }
  if(balleX < 35) {    
    balleVx *= -1;
    mur.play();
  }  
  if(balleY > 630) {
    if(score > highScore) {
      highScore = score;
    }
    score = 0;    
    if(vies > 0) {
      vies -= 1;
      etat = INIT;
      if(vies == 0) {  
        etat = OVER;
        gameover.play();        
      }
    }
  }  
  if(balleY < 45) {    
    balleVy *= -1;
    mur.play();
  }  
}

void rebondRaquette() {
  if(balleY > 575) {
    if(balleX > (raquetteX-50) && balleX < (raquetteX+50)) {
      balleY -= 1;
      balleVy *= -1;
      raquette.play();      
    }
  }
}
    
boolean rebond(float x1, float y1, float x2, float y2, 
  float bx, float by, float bw, float bh) {    
    //Rebonds verticaux
    if(x1 > bx && (bx+bw) > x1) {
      //Côté Bas
      if((by+bh) < y1 && y2 < (by+bh)) {
        balleVy *= -1;
        return true;
      }
      //Côté Haut
      if(by > y1 && y2 > by) {
        balleVy *= -1;
        return true;
      }
    }
    //Rebonds horizontaux
    if(y1 > by && (by+bh) > y1) { 
      //Côté Droit
      if((bx+bw) < x1 && x2 < (bx+bw)) {
        balleVx *= -1;
        return true;
      }
      //Côté Gauche
      if(bx > x1 && x2 > bx) {
        balleVx *= -1;
        return true;
      }
    }    
    return false;
  }

void rebondBoss() {  
  if(rebond(balleX,balleY,newBalleX,newBalleY,255,100,200,200) == true) {
    scoreBoss += 1;
  }
}

void pavage() {
  PImage tile = loadImage("tile.png");
  for (int i1 = 0; i1 < width-280; i1 += 130) {
    for (int i2 = 0; i2 < height; i2 += 76) {
      image(tile,i1,i2);      
    } 
    for (int i3 = -38; i3 < height; i3 += 76) {
      image(tile,i1+65,i3);      
    } 
  }
}

void cadre() {
  PImage wall1 = loadImage("wall1.png");
  PImage wall2 = loadImage("wall2.png"); 
  PImage plafond = loadImage("top.png");
  image(plafond,0,0);
  for (int i1 = 30; i1 < height; i1 += 105) {    
    image(wall2,0,i1);  
    image(wall2,width-280,i1);
  }
  for (int i2 = 95; i2 < height; i2 += 105) {    
    image(wall1,0,i2);
    image(wall1,width-280,i2);
  }
}

final int INIT = 0;
final int GO = 1;
final int OVER = 2;
final int WIN = 3;
int etat = INIT;

void afficheEcran() {  
  PImage arkanoid = loadImage("arkanoid.png" );  
  image(arkanoid,125,300,470,120);  
  PFont fonte = createFont("joystix.ttf", 20);  
  textFont(fonte);
  textSize(50);
  fill(255);
  text("GET READY",165,480);
  textSize(20);
  text("PRESS <SPACE> TO START",170,525);
  noFill();
}

void keyPressed() {
  if(key == ' ') {
    if(etat == INIT) {
      etat = GO;
      intro.stop();
      letsgo.play();
      delay(3200);
      balleX = mouseX; 
      balleY = 580;
    }
    if(etat == OVER) {
      etat = INIT;      
    }
  }
}

int highScore = 0;

final int nbColonnes = 13;
final int nbLignes = 8;
int nbBriques = nbColonnes*nbLignes;
final int briqueL = 50;
final int briqueH = 25;
//30 -> 620
int[][] briquesX = new int[nbLignes][nbColonnes];  
//100 -> 275
int[][] briquesY = new int[nbLignes][nbColonnes];
int[] couleurs = new int[24];
final int abscisseX = 30;  
final int ordonnéeY = 100;  

void initBriques() {  
  for(int i = 0; i < nbLignes; i++) {
    for(int j = 0; j < nbColonnes; j++) {
      briquesX[i][j] = abscisseX + (briqueL*j);
    }
  }
  for(int j = 0; j < nbColonnes; j++) {
    for(int i = 0; i < nbLignes; i++) {
      briquesY[i][j] = ordonnéeY + (briqueH*i);
    }
  }  
}

void afficheBriques() {
  rectMode(CORNER);  
  for(int i = 0; i < nbLignes; i++) {
    for(int j = 0; j < nbColonnes; j++) {
      strokeWeight(0);
      fill(255);
      rect(briquesX[i][j],briquesY[i][j],50,25,5.5); 
      noFill();
    }
  } 
}

void rebondBriques() {  
  for(int i = 0; i < nbLignes; i++) {
    for(int j = 0; j < nbColonnes; j++) {           
      if(rebond(balleX,balleY,newBalleX,newBalleY,briquesX[i][j],briquesY[i][j],briqueL,briqueH) == true) {
        brique.play();
        score += 10;
        briquesX[i][j] = -100;
        briquesY[i][j] = -100;        
        nbBriques -= 1;
      }       
    }  
  }  
}
