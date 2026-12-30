# Treeniseuranta: käyttöönotto

Tarvitset GitHub-tilin ja ilmaisen Supabase-tilin.

## 1. Tietokanta (Supabase)

1. Luo projekti ja aja `schema.sql` kohdassa **SQL Editor**.
2. Aseta yhteinen salasana pienillä kirjaimilla (isoilla ja pienillä ei ole eroa sivulla):
   ```sql
   insert into treeni.asetus (salasana)
   values (extensions.crypt('SALASANA', extensions.gen_salt('bf')))
   on conflict (yksi) do update set salasana = excluded.salasana;
   ```
3. Liitä projektin osoite ja julkinen avain (`sb_publishable_...`) tiedostoon `config.js`.

Julkinen avain saa näkyä GitHubissa. Älä koskaan lisää tänne salasanaa tai `sb_secret_`- tai `service_role`-avainta.

## 2. Sivu (GitHub Pages)

1. Luo repo, esimerkiksi `treeniseuranta`. Ilmaisella GitHub-tilillä Pages vaatii julkisen repon.
2. Lisää kaikki tämän kansion tiedostot repon juureen.
3. Avaa **Settings > Pages**, valitse **Deploy from a branch**, haara `main` ja kansio `/ (root)`.
4. Sivu avautuu osoitteeseen `https://KÄYTTÄJÄNIMI.github.io/treeniseuranta/`.

## 3. Puhelimeen

- iPhone: avaa Safarissa, **Jaa > Lisää Koti-valikkoon**.
- Android: avaa Chromessa, **valikko > Lisää aloitusnäytölle**.

Avaa sivu salasanalla kerran verkossa. Sen jälkeen sivu toimii myös ilman yhteyttä, ja merkinnät siirtyvät verkkoon yhteyden palattua.

## Ylläpito

- **Salasanan vaihto:** aja kohdan 1.2 komento uudella salasanalla. Jos haluat, että myös jo avatut puhelimet kysyvät uutta salasanaa, aja lisäksi `delete from treeni.avaimet;`.
- **Väärät yritykset:** 10 väärää yritystä lukitsee uudet avaukset 10 minuutiksi. Jo avatut puhelimet toimivat silti.
- **Käyttäjät:** JP ja Jouni ovat saman salasanan takana ja voivat nähdä toistensa treenit. Uusi käyttäjä lisätään `index.html`-tiedoston `USERS`-riville.
- **Tauko:** ilmainen projekti pysähtyy viikon käyttämättömyyden jälkeen. Tiedot säilyvät, ja projektin saa takaisin päälle Supabasen hallinnasta.
