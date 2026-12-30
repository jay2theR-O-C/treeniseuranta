# Treeniseuranta: käyttöönotto

Tarvitset GitHub-tilin ja ilmaisen Supabase-tilin.

## 1. Tietokanta (Supabase)

1. Luo projekti osoitteessa supabase.com. Valitse alueeksi EU.
2. Avaa **SQL Editor**, liitä `schema.sql` kokonaan ja paina **Run**.
3. Avaa **Authentication**, sen kirjautumistavoista **Email**, ja ota sähköpostin vahvistus pois päältä. Supabasen oma postipalvelu ei lähetä viestejä projektin ulkopuolisille, joten kaverit eivät muuten pääse sisään.
4. Aseta samassa kohdassa salasanan vähimmäispituudeksi 8.
5. Avaa **Settings > API Keys** ja kopioi julkinen avain (`sb_publishable_...`). Projektin osoite (`https://....supabase.co`) löytyy **Connect**-ikkunasta.
6. Liitä osoite ja avain tiedostoon `config.js`.

Julkinen avain saa näkyä GitHubissa. `sb_secret_`- ja `service_role`-avaimet eivät saa koskaan päätyä tänne.

## 2. Sivu (GitHub Pages)

1. Luo repo, esimerkiksi `treeniseuranta`. Ilmaisella GitHub-tilillä Pages vaatii julkisen repon.
2. Lisää kaikki tämän kansion tiedostot repon juureen.
3. Avaa **Settings > Pages**, valitse **Deploy from a branch**, haara `main` ja kansio `/ (root)`.
4. Sivu avautuu osoitteeseen `https://KÄYTTÄJÄNIMI.github.io/treeniseuranta/`.

## 3. Puhelimeen

- iPhone: avaa Safarissa, **Jaa > Lisää Koti-valikkoon**.
- Android: avaa Chromessa, **valikko > Lisää aloitusnäytölle**.

Avaa ja kirjaudu kerran verkossa. Sen jälkeen sivu toimii myös ilman yhteyttä, ja merkinnät siirtyvät tilille yhteyden palattua.

## 4. Kun kaverit ovat luoneet tilinsä

Sulje uusien käyttäjien rekisteröinti Supabasen Authentication-asetuksista. Muuten kuka tahansa osoitteen löytävä voi luoda tilin.

## Ylläpito

- **Unohtunut salasana:** sivu ei lähetä palautusviestiä. Aseta väliaikainen salasana SQL Editorissa, ja käyttäjä vaihtaa sen kohdasta Ohjeet > Oma tili:
  ```sql
  update auth.users
  set encrypted_password = extensions.crypt('VÄLIAIKAINEN', extensions.gen_salt('bf'))
  where email = 'kaveri@example.com';
  ```
- **Käyttäjän poisto:** Authentication > Users. Treenitiedot poistuvat samalla.
- **Tauko:** ilmainen projekti pysähtyy viikon käyttämättömyyden jälkeen. Tiedot säilyvät, ja projektin saa takaisin päälle Supabasen hallinnasta.
- **Näkyvyys:** käyttäjät eivät näe toistensa tietoja, mutta projektin omistaja näkee tietokannan sisällön. Kerro se kavereille.
- **Käyttäjävalikko:** yläpalkin käyttäjät (JP, Jouni) käyttävät samaa tiliä, mutta painot ja treenit ovat erikseen. Samalla tilillä molemmat voivat nähdä ja muokata toistensa merkintöjä. Uusi käyttäjä lisätään `index.html`-tiedoston `USERS`-riville.
