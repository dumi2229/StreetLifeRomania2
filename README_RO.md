# STREET LIFE: ROMANIA — prototip

Acesta este un proiect de pornire Godot 4 pentru un prototip 3D Android.

## Ce conține
- o zonă urbană demonstrativă construită din forme 3D simple;
- un personaj controlabil cu tastele WASD/săgeți;
- o mașină demonstrativă;
- un buton pentru intrarea/ieșirea din mașină;
- cameră de urmărire simplă.

## Important
Acesta NU este încă un joc complet și NU este un APK. Este scheletul proiectului, pentru a putea construi și testa baza în Godot 4.3 sau o versiune 4.x compatibilă.

## Deschidere
1. Instalează Godot 4.x.
2. Deschide Project Manager.
3. Alege Import și selectează fișierul `project.godot` din acest folder.
4. Apasă Run Project.

## Următoarele etape
1. Controale tactile reale: joystick, accelerație, frână și direcție.
2. Cameră first-person și third-person pentru mașină.
3. Modele 3D originale pentru mașini și clădiri.
4. Hartă mai mare inspirată de Craiova.
5. Optimizare Android și export APK.
6. Multiplayer cu server dedicat și testare.

Pentru export APK sunt necesare Godot export templates și Android SDK/JDK configurate. Un APK nu este inclus în acest pachet.


## Actualizare prototip 0.2
- joystick tactil pentru deplasarea personajului;
- butoane tactile pentru accelerație, frână și direcție;
- buton de schimbare a camerei mașinii (exterior/interior);
- comenzile tactile sunt create în interfața jocului.

Notă: prototipul este încă experimental. Poziționarea comenzilor poate necesita ajustări pe diferite rezoluții Android, iar camera interioară este o vedere simplificată, nu un bord 3D detaliat.


## Actualizare prototip 0.3 — mașină detaliată
- caroserie sedan clasică inspirată de Dacia 1310, cu forme originale de blocaj;
- geamuri, bare cromate, faruri și stopuri;
- patru roți cu butuci;
- interior demonstrativ: bord, scaune, coloană și volan;
- vedere din cockpit poziționată la șofer;
- roțile se rotesc odată cu deplasarea, iar cele din față virează.

Aceasta este geometrie provizorie generată procedural, nu o replică exactă sau un model final de Dacia.


## Actualizare prototip 0.4 — cartier demonstrativ
- blocuri de apartamente cu ferestre;
- două magazine cu firme 3D;
- benzinărie demonstrativă cu copertină și pompe;
- trotuare, stâlpi de iluminat și copaci;
- trei mașini AI care circulă pe un traseu simplificat.

Traficul este demonstrativ: nu are încă semafoare, reguli rutiere, evitare de coliziuni sau navigație complexă. Clădirile și obiectele sunt forme procedurale provizorii.


## Actualizare prototip 0.5 — economie și interacțiuni
- bani virtuali afișați în HUD;
- combustibil virtual și alimentare la benzinărie pentru 80 lei;
- rafturi și tejghea demonstrative în magazine;
- buton contextual de interacțiune în apropierea magazinelor/benzinăriei.

## Actualizare prototip 0.6 — primul job
- buton pentru pornirea unei misiuni de livrare;
- marker de destinație;
- recompensă de 180 lei la predarea livrării;
- progres și recompensă afișate prin mesaje/HUD.

Aceste sisteme sunt demonstrative și locale: nu există încă salvare persistentă, economie multiplayer, inventar real sau magazine cu produse cumpărabile.


## Actualizare prototip 0.7 — salvarea progresului
- salvare locală în fișierul `user://streetlife_save.json`;
- se păstrează banii, combustibilul, poziția personajului și livrarea activă;
- încărcare automată la pornirea proiectului;
- buton manual „SALVEAZĂ”.

Salvarea este locală pe dispozitivul de test. Nu este sincronizată online și nu protejează progresul împotriva modificării fișierelor.


## Actualizări 0.8–1.1 — patru pași noi
1. **Apartament cumpărabil:** locuința demonstrativă costă 300 lei; intrare și ieșire din interior.
2. **Mobilier:** două niveluri de îmbunătățire vizuală, câte 100 lei fiecare.
3. **Garaj personal:** garaj demonstrativ cumpărabil cu 200 lei; parcarea mută mașina în garaj.
4. **Personalizare auto:** prima vopsea albastră costă 120 lei și schimbă vizual caroseria, dacă nodul caroseriei este disponibil.

Starea apartamentului, nivelul mobilierului, garajul și vopseaua sunt incluse în salvarea locală. Interacțiunile sunt încă prototip; nu există proprietăți multiplayer, inventar sau garaj persistent online.


## Actualizări 1.2–2.1 — următoarele 10 etape
1. Job Poliție: contract demonstrativ de patrulare RP.
2. Job Ambulanță: contract demonstrativ de intervenție RP.
3. Job Taxi: contract demonstrativ de cursă urbană.
4. Job Șofer TIR: contract demonstrativ de transport.
5. Job Construcții: contract demonstrativ de lucrare.
6. Inventar: afișare obiecte locale (telefon, apă, trusă, vestă).
7. Telefon: ecran textual cu contacte, GPS, bancă virtuală și anunțuri planificate.
8. Crew: creare de grup local și contor demonstrativ de membri; fără invitații online încă.
9. Vreme și atmosferă: comutare între senin, înnorat, ploaie simplificată și seară; ceas intern.
10. Profil și rang: rang calculat după banii virtuali și afișarea profilului.

**Limitări:** contractele folosesc același marker demonstrativ și nu simulează încă toate sarcinile specifice fiecărei meserii. Telefonul, crew-ul, vremea și joburile sunt locale; nu există server multiplayer, apeluri reale, GPS rutier complet sau sincronizare online. Codul necesită verificare în Godot înainte de export.
