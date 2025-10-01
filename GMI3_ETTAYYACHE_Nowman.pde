// arkanoid = https://www.dailymotion.com/video/x5f1vv
/////////////////////////////////////////////////////
//
// Arkanoid
// DM2 "UED 131 - Programmation impérative" 2022-2023
// NOM         : Ettayyache
// Prénom      : Nowman
// N° étudiant : 20221677
//
// Collaboration avec : Hugo et Mathis, qui m'ont aidé à comprendre le principe
// de la fonction rebond().
/////////////////////////////////////////////////////
import processing.sound.*;

//===================================================
// les variables globales
//===================================================

/////////////////////////////
// Pour les effets sonores //
/////////////////////////////
SoundFile intro;
SoundFile mur;
SoundFile raquette;
SoundFile letsgo;
SoundFile gameover;
SoundFile brique;
/////////////////////////////
// Pour la balle           //
/////////////////////////////
final int balleD = 10;
final int balleVitesse = 10;
float newBalleX;
float newBalleY;
float balleX; 
float balleY; 
float balleVx;
float balleVy;
float angle = random(5*QUARTER_PI,7*QUARTER_PI);
/////////////////////////////
// Pour la raquette        //
/////////////////////////////
int raquetteX;
int raquetteY;
final int raquetteL = 100;
final int raquetteH = 20;
//80 est la coordonnée minimale de la raquette telle que cette dernière est 
//centrée sur X et que son bord gauche ne dépasse pas du cadre.
final int minX = 80;
//630 est la coordonnée maximale de la raquette telle que cette dernière est 
//centrée sur X et que son bord droit ne dépasse pas du cadre.
final int maxX = 630;
final int minY = 620;
final int centreX = 355;
/////////////////////////////
// Pour la zone de jeu     //
/////////////////////////////

/////////////////////////////
// Pour les briques        //
/////////////////////////////
final int nbColonnes = 13;
final int nbLignes = 8;
int nbBriques = nbColonnes*nbLignes;
final int briqueL = 50;
final int briqueH = 25;
int[][] briquesX = new int[nbLignes][nbColonnes];
int[][] briquesY = new int[nbLignes][nbColonnes];
final int abscisseX = 30;  
final int ordonnéeY = 100;
/////////////////////////////
// Pour le "boss"          //
/////////////////////////////
int scoreBoss = 0;
boolean presenceCage = true;
/////////////////////////////
// Pour le contrôle global //
/////////////////////////////
final int INIT = 0;
final int GO = 1;
final int OVER = 2;
final int WIN = 3;
int etat;
int vies;
////////////////////////////////////
// Pour la gestion de l'affichage //
////////////////////////////////////
int score = 0;
int highScore = 0;
//===================================================
// l'initialisation
//===================================================
void setup() {  
//On initialise la taille de l'écran, ainsi que les coordonnées de la balle,
//de la raquette et des briques à casser. 
  size(960,630);    
  initBalleEtRaquette();  
  initBriques();
//Nous initialisons également l'état du jeu au lancement de la partie ( INIT ) 
//et le nombre de vies du joueur, puis assignons aux variables sonores les fichiers 
//correspondants.
  initJeu();
  intro = new SoundFile(this, "intro.mp3");
  mur = new SoundFile(this, "mur.mp3");
  raquette = new SoundFile(this, "raquette.mp3");
  letsgo = new SoundFile(this, "letsgo.mp3");
  gameover = new SoundFile(this, "gameover.mp3");
  brique = new SoundFile(this, "brique.mp3");
//Enfin, nous jouons le son "intro".
  intro.play();  
}

//===================================================
// l'initialisation de la balle et de la raquette
//===================================================

void initBalleEtRaquette() {
//On iniialise l'abscisse de la raquette au centre de l'espace de jeu, et son ordonnée de telle
//sorte à ce que le dessus de la raquette se situe à 50 pixel du bas de la fenêtre.
//Pour ce qui est de la balle, son ordonnée sera celle du dessus de la raquette. 
  raquetteX = centreX;
  raquetteY = height-40;
  balleX = raquetteX; 
  balleY = height-50; 
//Puis nous assignons les valeurs des vecteurs vitesse de la balle, via une multiplication entre la variable
//balleVitesse et la valeur cos/sin de la variable angle.
  balleVx = balleVitesse*cos(angle);
  balleVy = balleVitesse*sin(angle);
}

//===================================================
// l'initialisation des briques
//===================================================
void initBriques() {
//Nous remplissons les tableaux briquesX[][] et briquesY[][] avec les coordonnées horizontales
//et verticales des briques ( qui seront affichées depuis leurs coins supérieur gauche ) en ajoutant
//à chaque tour de boucle la largeur ou la hauteur des briques aux constantes abscisseX et ordonnéeY
//qui définiront l'abscisse briquesX[0][0] et l'ordonnée briquesY[0][0]. 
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
//Afin d'afficher les briques, on appelle la fonction rectMode(CORNER) pour les faire apparaître
//depuis les coordonnées de leur coin supérieur gauche.
  rectMode(CORNER);  
//Ensuite, pour chaque lignes, on affiche une colonne de briques en se servant des indices i et j
//( que l'on assigne à briquesX et briquesY ). 
  for(int i = 0; i < nbLignes; i++) {
    for(int j = 0; j < nbColonnes; j++) {
      strokeWeight(0);
      fill(255);
      rect(briquesX[i][j],briquesY[i][j],50,25,5.5); 
      noFill();
    }
  } 
}
//===================================================
// l'initialisation de la partie
//===================================================
void initJeu() {
  etat = INIT;
  vies = 3;
}

//===================================================
// la boucle de rendu
//===================================================
void draw() {
//Si on est dans l'état GO, on enclenche le mouvement de la balle ainsi que son rebond 
//sur les murs et la raquette. 
  if(etat == GO) {
    deplaceBalle(); 
  //Une fois que les briques auront toutes été détruites, on activera le rebond sur la cage
  //du boss, qui disparaîtra et fera passer le jeu dans l'état WIN si la balle la touche 10 fois.
    if(nbBriques == 0) {      
      rebondBoss(balleX,balleY,newBalleX,newBalleY); 
      if(scoreBoss == 10) {
        presenceCage = false;
        etat = WIN;
      }
    }     
    rebondBriques(balleX,balleY,newBalleX,newBalleY);
    miseAJourBalle();    
    rebondMurs();  
    rebondRaquette();   
  }  
//Puis nous faisons appel à la fonction afficheJeu(), qui affichera les éléments situés dans l'espace 
//de jeu ainsi que le cartouche.
  afficheJeu();  
//Si l'état du jeu est à INIT, on appelle la fonction afficheEran(), s'il est à OVER on affiche le
//texte "GAME OVER", et s'il est à WIN on affiche le texte "WIN", tous avec la même police que les 
//textes du cartouche.
  if(etat == INIT) {
    afficheEcran("GET READY");      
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

//===================================================
// gère les rebonds sur les murs
//===================================================
void rebondMurs() {
//Rebond horizontal droit
  if(balleX > (width-285)) {    
    balleVx *= -1;
    mur.play();
  }
//Rebond horizontal gauche  
  if(balleX < 35) {    
    balleVx *= -1;
    mur.play();
  }  
//Rebond vertical bas  
  if(balleY > 630) {
  //Si la balle atteint le bas de l'écran, on met à jour le score et highScore. 
    if(score > highScore) {
      highScore = score;
    }
    score = 0;   
  //Tant qu'il reste au moins une vie au joueur, nous diminuons le nombre de vies 
  //et repassons dans l'état INIT. 
    if(vies > 0) {
      vies -= 1;
      etat = INIT;
  //Si le joueur n'as plus de vies, on passe dans l'état OVER.    
      if(vies == 0) {  
        etat = OVER;
        gameover.play();        
      }
    }
  }  
//Rebond vertical haut 
  if(balleY < 45) {    
    balleVy *= -1;
    mur.play();
  }  
}

//===================================================
// gère le rebond sur la raquette
//===================================================
void rebondRaquette() {
//Si la balle atteint la raquette, elle rebondit dessus.
   if(balleY > 575) {
    if(balleX > (raquetteX-50) && balleX < (raquetteX+50)) {
      balleY -= 1;
      balleVy *= -1;
      raquette.play();      
    }
  }
}

//===================================================
// gère le rebond sur une "boîte"
// --------------------------------------------------
// (x1, y1) = l'ancienne position de la balle
// (x2, y2) = la nouvelle position de la balle
// (bx, by) = le coin supérieur gauche de la boîte
// (bw, bh) = la largeur et la hauteur de la boîte
// --------
// résultat = vrai si rebond / faux sinon
// --------
// met à jour la vitesse de la balle en fonction du 
// rebond
//===================================================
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

//===================================================
// gère le rebond sur les briques
// --------------------------------------------------
// (x1, y1) = l'ancienne position de la balle
// (x2, y2) = la nouvelle position de la balle
//===================================================
void rebondBriques(float x1, float y1, float x2, float y2) {
//Pour gèrer le rebond sur les briques, on fait appel à la fonction rebond(), et on
//actualise le score ainsi que le nombre total de briques. Lorsqu'un rebond est détecté 
//sur une des briques, on change ses coordonnées en -100 afin de la faire "disparaître"
//de l'écran.
  for(int i = 0; i < nbLignes; i++) {
    for(int j = 0; j < nbColonnes; j++) {           
      if(rebond(x1,y1,x2,y2,briquesX[i][j],briquesY[i][j],briqueL,briqueH) == true) {
        brique.play();
        score += 10;
        briquesX[i][j] = -100;
        briquesY[i][j] = -100;        
        nbBriques -= 1;
      }       
    }  
  }  
}

//===================================================
// gère le rebond sur le boss
// --------------------------------------------------
// (x1, y1) = l'ancienne position de la balle
// (x2, y2) = la nouvelle position de la balle
//===================================================
void rebondBoss(float x1, float y1, float x2, float y2) {
//On fait appel à la fonction rebond avec les coordonnées de la cage du boss, et
//on incrémente la variable scoreBoss à chaque rebond.
  if(rebond(x1,y1,x2,y2,255,100,200,200) == true) {
    scoreBoss += 1;
  }
}

//===================================================
// calcule la nouvelle position de la balle
//===================================================
void deplaceBalle() {
//Pour faire bouger la balle, on attribue aux variables newBalleX et newBalleY
//la somme du vecteur vitesse correspondant et de l'ancienne position de la balle.
  newBalleX = balleX + balleVx;
  newBalleY = balleY + balleVy;
}

//===================================================
// met à jour la position de la balle
//===================================================
void miseAJourBalle() {
//Pour mettre à jour la position de la balle, on stocke les valeurs des variables
//newBalleX et newBalleY dans les variables balleX et balleY.  
  balleX = newBalleX;
  balleY = newBalleY;
}

//===================================================
// affiche un écran, avec un message
// --------------------------------------------------
// msg = le message à afficher
//===================================================
void afficheEcran(String msg) {
//On affiche le logo "arkanoid.png" ainsi que le message "PRESS <SPACE> TO START"
//en dessous de ce dernier, mais avec entre les deux le message "msg" prit en paramètre.
  PImage arkanoid = loadImage("arkanoid.png" );  
  image(arkanoid,125,300,470,120);  
  PFont fonte = createFont("joystix.ttf", 20);  
  textFont(fonte);
  textSize(50);
  fill(255);
  text(msg,165,480);
  textSize(20);
  text("PRESS <SPACE> TO START",170,525);
  noFill();
}

//===================================================
// fait le dessin de pavage au fond
//===================================================
void pavage() {
//On initialise la variable tile qui contiendra l'image "tile.png".
  PImage tile = loadImage("tile.png");
//Puis, on affiche de gauche à droite des colonnes de tile espacées entre elles,
//l'une démarrant verticalement à X = 0, et l'autre à X = -38 ( 38 représentant 
//la moitié d'une image tile en pixel ) afin que chaque colonnes puissent s'emboîter
//horizontalement.
  for (int i1 = 0; i1 < width-280; i1 += 130) {
    for (int i2 = 0; i2 < height; i2 += 76) {
      image(tile,i1,i2);      
    } 
    for (int i3 = -38; i3 < height; i3 += 76) {
      image(tile,i1+65,i3);      
    } 
  }
}

//===================================================
// affiche le cadre
//===================================================
void cadre() {
//Pour créer le cadre, on initialise les variables wall1, wall2 et plafond, puis on affiche
//en premier lieu l'image de la variable plafond. 
  PImage wall1 = loadImage("wall1.png");
  PImage wall2 = loadImage("wall2.png"); 
  PImage plafond = loadImage("top.png");
  image(plafond,0,0);
//Ensuite, à la fois sur le mur droit et le mur gauche, on affiche successivement les images
//des variables wall1 et wall2 de sorte à ce qu'elles s'emboîtent parfaitement.
  for (int i1 = 30; i1 < height; i1 += 105) {    
    image(wall2,0,i1);  
    image(wall2,width-280,i1);
  }
  for (int i2 = 95; i2 < height; i2 += 105) {    
    image(wall1,0,i2);
    image(wall1,width-280,i2);
  }
}

//===================================================
// formate le score sur 6 chiffres
// --------------------------------------------------
// score = le score à afficher
// --------
// résultat = une chaîne de caractères sur 6 chiffres
//===================================================
String formatScore(int score) {
//Pour formater le score sur 6 chiffres, on déclare une variable locale "s" pour  
//utiliser la fonction nf() sur l'entier score prit en paramètre.
  String s = nf(score, 6);
  return s;   
}

//===================================================
// affiche le cartouche de droite
//===================================================
void cartouche() {
//Nous dessinons en premier lieu un grand rectangle noir à droite de l'écran, qui contiendra
//les éléments du cartouche.
  fill(0);
  rect(710,0,360,630);  
//On crée la variable "arkanoid" à laquelle on assigne l'image du titre Arkanoid, que l'on viendra donc 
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
//On fait appel à la fonction formatScore pour afficher les textes de score et highScore sur 6 chiffres.   
  text(formatScore(score),785,125);
  text(formatScore(highScore),785,225);
  text(vies,825,375);
  text("COPYRIGHT",770,550);
  text("N. ETTAYYACHE",735,570);
  text("@ 2022",790,590);
}

//===================================================
// affiche le boss dans sa cage
//===================================================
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
//Puis nous avons la bouche, constituée de deux traits noirs inclinés vers le bas dans des 
//directions opposées, mais reliés au centre.
  stroke(0);
  line(260,224,250,221);
  line(250,221,240,224);
//Enfin, si la variable booléenne presenceCage a pour valeur true, nous affichons l'image 
//"cage.png" par-dessus le boss. Cette dernière disparaîtra si la cage est touchée 10 fois
//( donc si la valeur de presenceCage devient false ).
if(presenceCage == true) {
    PImage cage = loadImage("cage.png" );
    image(cage, 0, 0);
  }
  popMatrix();
}

//===================================================
// affiche la balle
//===================================================
void afficheBalle() {
//On attribue la valeur 255 à la fonction fill pour colorer la balle en blanc, dont les coordonnées
//correspondront aux valeurs des variables balleX et balleY.
  stroke(0);
  fill(255,255,255);
  ellipse(balleX,balleY,10,10);
}

//===================================================
// affiche la raquette
//===================================================
void afficheRaquette() {  
//On initialise la couleur blanche de la raquette.
  fill(255,255,255);
//Puis, nous dessinons la raquette ( sans bordures ) de coordonnées raquetteX et raquetteY,
//et de taille raquetteL et raquetteH. Nous nous servons ensuite de la fonction rectMode(CENTER) pour que 
//la raquette soit centrée sur les coordonnées choisies, mais également de la fonction rectMode(CORNER) 
//une fois la raquette dessinée afin que les autres appels à la fonction rect() ne s'en retrouvent pas
//négativement affectés ( comme par exemple celui de la fonction cartouche() ). Enfin, on attribuera 
//un cinquième argument ( 5.5 ) pour dessiner la raquette, de sorte à ce que ses bords soient arrondis 
//et non pointus.
  noStroke();
  rectMode(CENTER);
  rect(raquetteX,raquetteY,raquetteL,raquetteH,5.5);
  rectMode(CORNER);
}

//===================================================
// affiche le jeu
//===================================================
void afficheJeu() {
//Afin d'afficher les éléments dans le bon ordre, on appelle les fonctions
//dessinant/affichant des figures de fond ( comme le pavage ) en premier dans 
//afficheJeu(), et les fonctions dessinant/affichant des figures de premier 
//plan ( comme la balle ) en dernier.
  pavage();
  cartouche();
  boss();  
//Pour ce qui est de la raquette,de la balle et des briques, on les affiche
//seulement si nous sommes dans l'état GO.
  if(etat == GO) {    
    afficheRaquette();
    afficheBalle();    
    afficheBriques();    
  }  
  cadre();  
}

//===================================================
// gère les interactions clavier
//===================================================
void keyPressed() {
  if(key == ' ') {
  //Lorsque la touche espace est pressée et que le jeu est dans l'état INIT,
  //alors on passe dans l'état GO tout en arrêtant le son intro, pour jouer le
  //son letsgo à la place. Grâce à la fonction delay(), on attend 3,2 secondes
  //avant d'initialiser ( ou réinitialiser ) les coordonnées de la balle sur la
  //raquette.
    if(etat == INIT) {
      etat = GO;
      intro.stop();
      letsgo.play();
      delay(3200);
      balleX = mouseX; 
      balleY = 580;
    }
  //Si on est dans l'état OVER, on passe de nouveau dans l'état INIT.
    if(etat == OVER) {
      etat = INIT;      
    }
  }
}

//===================================================
// gère les interactions souris
//===================================================
void mouseMoved() {
//En plus de faire en sorte que lorsque la souris est bougée, la valeur de 
//la variable raquetteX se calque sur celle de mouseX, nous utilisons la 
//fonction constrain(), qui empêchera la valeur de mouseX d'être supérieure
//à celle de maxX et d'être inférieure à celle de minX.
  raquetteX = constrain(mouseX,minX,maxX);
}
