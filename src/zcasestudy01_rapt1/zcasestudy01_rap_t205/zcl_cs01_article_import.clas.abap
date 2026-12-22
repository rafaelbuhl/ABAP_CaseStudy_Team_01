CLASS zcl_cs01_article_import DEFINITION
  PUBLIC
  FINAL
  CREATE PUBLIC.

  PUBLIC SECTION.
    INTERFACES if_oo_adt_classrun.
ENDCLASS.

CLASS zcl_cs01_article_import IMPLEMENTATION.

  METHOD if_oo_adt_classrun~main.

    " Aus artikelexport(3).csv extrahierte und bereinigte Daten
    " Artikel-ID | Hersteller-Nr. | Nettopreis | Aktiv | Name DE
    DATA(lt_source) = VALUE string_table(
      ( `P004|A87FF|4.2017|0|akku` )
      ( `P067|735B9|16.7227|1|CageR wasserdichte Box für Controller/Handy/etc.` )
      ( `P068|A3F39|8.3193|1|Flaschenhalter aus Aluminium` )
      ( `P069|14BFA|16.7227|1|Aktive Vorladeschaltung` )
      ( `P070|7CBBC|52.8571|0|Watts Up (Wattmeter)` )
      ( `P071|E2C42|75.5462|0|Sparset: Linergy Watts Up (Wattmeter) - 11,1V 2100mAh Zusatzakku - Ladegerät` )
      ( `P072|32BB9|58.7395|1|Unterspannungsschutzschaltung 12-48V 40A` )
      ( `P073|D2DDE|0.8319|1|Kunststoffverbinder für Headway 38120/38140 Einzelzellen` )
      ( `P074|AD61A|0.8319|1|Kunststoffverbinder für Headway 40160 Einzelzellen` )
      ( `P075|D09BF|0.5798|1|Metallverbinder 2-fach für Headway 38120, 38140 Einzelzellen` )
      ( `P076|FBD79|0.5798|1|Metallverbinder 2-fach für Headway 40160 Einzelzellen` )
      ( `P077|28DD2|1.0000|1|Metallverbinder 4-fach für Headway 38120, 38140 Einzelzellen` )
      ( `P078|35F4A|1.0000|1|Metallverbinder 4-fach für Headway 40160 Einzelzellen` )
      ( `P079|D1FE1|1.6723|1|Hilumin Band (Nickelband) 10mm x 0,15mm (1m) zum Löten und Punktschweissen` )
      ( `P080|F033A|2.5126|1|Hilumin Band (Nickelband) 10mm x 0,15mm (50Stk je 26mm) zum Löten und Punktschweissen` )
      ( `P081|43EC5|2.9328|1|Hilumin Band (Nickelband) 10mm x 0,15mm (50Stk je 39mm) zum Löten und Punktschweissen` )
      ( `P082|9778D|0.0000|0|Schweißband gestanzt 12 Zellen 18650, 0,1mm 1kg (1kg≅270 Stk)` )
      ( `P083|FE9FC|1.0000|1|Silikonkabel 1,5mm²/AWG 18 - ROT 1m` )
      ( `P084|68D30|1.0000|1|Silikonkabel 1,5mm²/AWG 18 - SCHWARZ 1m` )
      ( `P085|3EF81|1.3361|1|Silikonkabel 2,5mm²/AWG 14 - ROT 1m` )
      ( `P086|93DB8|1.3361|1|Silikonkabel 2,5mm²/AWG 14 - SCHWARZ 1m` )
      ( `P087|C7E12|2.3445|1|Silikonkabel 4mm²/AWG 12 - ROT 1m` )
      ( `P088|2A38A|2.3445|1|Silikonkabel 4mm²/AWG 12 - SCHWARZ 1m` )
      ( `P089|76479|3.6050|1|Silikonkabel 6mm²/AWG 10 - ROT 1m` )
      ( `P090|86139|3.6050|1|Silikonkabel 6mm²/AWG 10 - SCHWARZ 1m` )
      ( `P091|54229|5.0336|1|Silikonkabel 8mm²/AWG 9 - ROT 1m` )
      ( `P092|92CC2|5.0336|1|Silikonkabel 8mm²/AWG 9 - SCHWARZ 1m` )
      ( `P093|98DCE|3.7731|1|Silikonkabel 10mm²/AWG 8 - ROT 1m` )
      ( `P094|F4B9E|3.7731|1|Silikonkabel 10mm²/AWG 8 - SCHWARZ 1m` )
      ( `P095|812B4|6.7143|1|Kabel 20mm²/AWG 4 - ROT 1m mit PVC Ummantelung` )
      ( `P096|26657|6.7143|1|Kabel 20mm²/AWG 4 - SCHWARZ 1m mit PVC Ummantelung` )
      ( `P097|E2EF5|10.0756|1|Kabel 30mm²/AWG 2 - ROT 1m mit PVC Ummantelung` )
      ( `P098|ED3D2|10.0756|1|Kabel 30mm²/AWG 2 - SCHWARZ 1m mit PVC Ummantelung` )
      ( `P099|AC627|1.5966|1|Kabel XHR 3-polig (2s) für BMS-, Balanceranschluss` )
      ( `P100|F8991|1.9328|1|Kabel XHR 4-polig (3s) für BMS-, Balanceranschluss` )
      ( `P101|38B3E|2.2689|1|Kabel XHR 5-polig (4s) für BMS-, Balanceranschluss` )
      ( `P102|EC895|2.6050|1|Kabel XHR 6-polig (5s) für BMS-, Balanceranschluss` )
      ( `P103|6974C|2.9412|1|Kabel XHR 7-polig (6s) für BMS-, Balanceranschluss` )
      ( `P104|C9E10|3.2773|1|Kabel XHR 8-polig (7s) für BMS-, Balanceranschluss` )
      ( `P105|65B9E|3.6134|1|Kabel XHR 9-polig (8s) für BMS-, Balanceranschluss` )
      ( `P106|F0935|3.9496|1|Kabel XHR 10-polig (9s) für BMS-, Balanceranschluss` )
      ( `P107|A97DA|4.2857|1|Kabel XHR 11-polig (10s) für BMS-, Balanceranschluss` )
      ( `P108|A3C65|4.6218|1|Kabel XHR 12-polig (11s) für BMS-, Balanceranschluss` )
      ( `P109|2723D|4.9580|1|Kabel XHR 13-polig (12s) für BMS-, Balanceranschluss` )
      ( `P110|5F93F|5.2941|1|Kabel XHR 14-polig (13s) für BMS-, Balanceranschluss` )
      ( `P111|698D5|5.6303|1|Kabel XHR 15-polig (14s) für BMS-, Balanceranschluss` )
      ( `P112|7F6FF|5.9664|1|Kabel XHR 16-polig (15s) für BMS-, Balanceranschluss` )
      ( `P113|73278|6.3025|1|Kabel XHR 17-polig (16s) für BMS-, Balanceranschluss` )
      ( `P114|5FD0B|16.7227|0|Crimpzange für 15A und 30A Anderson Power Poles` )
      ( `P115|2B449|41.9328|1|Crimpzange für Anderson Power Poles 15A, 30A und 45A` )
      ( `P116|C4514|41.9328|1|Crimpzange für Anderson Power Poles 50A und 75A` )
      ( `P117|EB160|15.0420|1|Metallpin und Kontakt Einschieber, Entferner` )
      ( `P118|5EF05|210.0000|1|VarioLine Umbausatz Pedelec, E-Bike 250W 20"-28" (128mm) VR 20km/h` )
      ( `P119|07E1C|210.0000|1|VarioLine Umbausatz Pedelec, E-Bike 250W 20"-28" (128mm) VR 26km/h` )
      ( `P120|DA4FB|247.8151|0|EasyLine Umbausatz Pedelec, E-Bike 250W 20"-28" (128mm) VR 26km/h` )
      ( `P121|4C56F|247.8151|0|EasyLine Umbausatz Pedelec, E-Bike 250W 20"-28" (128mm) VR 20km/h` )
      ( `P122|A0A08|210.0000|1|VarioLine Umbausatz Pedelec, E-Bike 250W 20"-28" (128mm) HR 20km/h` )
      ( `P123|202CB|210.0000|1|VarioLine Umbausatz Pedelec, E-Bike 250W 20"-28" (128mm) HR 26km/h` )
      ( `P124|C8FFE|247.8151|0|EasyLine Umbausatz Pedelec, E-Bike 250W 20"-28" (128mm) HR 20km/h` )
      ( `P125|3DEF1|247.8151|0|EasyLine Umbausatz Pedelec, E-Bike 250W 20"-28" (128mm) HR 26km/h` )
      ( `P126|06905|33.5294|1|VarioLine Controller 14A 36V/48V (mit Hallsensoranschluss)` )
      ( `P127|EC5DE|33.5294|1|VarioLine Controller 14A 36V/48V (ohne Hallsensoranschluss)` )
      ( `P128|76DC6|37.7311|1|VarioLine Controller 17A 36V/48V (mit Hallsensoranschluss)` )
      ( `P129|D1F49|37.7311|1|VarioLine Controller 17A 36V/48V (ohne Hallsensoranschluss)` )
      ( `P130|9B861|54.5378|1|VarioLine Controller 20A 36V/48V (mit Hallsensoranschluss)` )
      ( `P131|1AFA3|54.5378|1|VarioLine Controller 20A 36V/48V (ohne Hallsensoranschluss)` )
      ( `P132|65DED|67.1429|1|VarioLine Controller 30A 36V/48V (mit Hallsensoranschluss)` )
      ( `P133|9FC3D|117.5630|0|EasyLine Controller 15A 36V komplett` )
      ( `P134|02522|15.8824|1|VarioLine Daumengas mit Tempomat und Akkuzustandsanzeige` )
      ( `P135|7F1DE|15.8824|1|VarioLine Drehgasgriff mit Tempomat und Akkuzustandsanzeige` )
      ( `P136|42A0E|10.8403|1|VarioLine 3-Stufenschalter` )
      ( `P137|3988C|8.3193|1|VarioLine 2 Bremsen mit Unterbrecherkontakt` )
      ( `P138|013D4|16.7227|1|VarioLine Pedelec Sensor mit Magnetscheibe` )
      ( `P139|E00DA|22.6050|1|Schraubkranz 7-fach` )
      ( `P140|13859|24.2857|1|Schraubkranz 8-fach` )
      ( `P141|0F28B|27.6471|1|Schraubkranz 9-fach` )
      ( `P144|0A09C|176.3866|1|ACS 128mm 250W Fahrrad-Motor eingespeicht 26km/h (Hinterrad)` )
      ( `P145|2B24D|167.9832|1|ACS 128mm 250W Fahrradmotor lose (Vorderrad)` )
      ( `P147|8D5E9|235.2101|1|ACS 205mm Motor 250-1500W 20"-28" 26km/h (Hinterrad)` )
      ( `P148|47D1E|252.0168|1|ACS 205mm Motor 250-1500W 20"-28" 33km/h (Hinterrad)` )
      ( `P149|F2217|235.2101|1|ACS 205mm Motor 250-1500W 20"-28" 26km/h (Vorderrad)` )
      ( `P150|7EF60|252.0168|1|ACS 205mm Motor 250-1500W 20"-28" 33km/h (Vorderrad)` )
    ).

    DATA lv_inserted TYPE i.
    DATA lv_skipped  TYPE i.
    DATA lv_texts    TYPE i.
    DATA lv_now      TYPE timestampl.
    DATA ls_article  TYPE zcs01_article.
    DATA ls_text     TYPE zcs01_articlet.

    GET TIME STAMP FIELD lv_now.
    DATA(lv_user) = sy-uname.

    TRY.
        LOOP AT lt_source INTO DATA(lv_line).
          SPLIT lv_line AT '|' INTO DATA(lv_id)
                                   DATA(lv_mpn)
                                   DATA(lv_price)
                                   DATA(lv_active)
                                   DATA(lv_name).

          CLEAR: ls_article, ls_text.

          " P-Praefix verhindert Konflikte mit den A-Testartikeln.
          ls_article-itemid = lv_id.
          ls_article-brand = 'Linergy'.
          " In der CSV ist p_model leer, daher Hersteller-Nr. verwenden.
          ls_article-model = lv_mpn.
          ls_article-price = CONV decfloat34( lv_price ).
          " Annahme: EUR und Stueck; die Quelle enthaelt keine Einheit/Waehrung.
          ls_article-currency = 'EUR'.
          ls_article-unit = 'ST'.
          ls_article-active = xsdbool( lv_active = '1' ).
          ls_article-created_by = lv_user.
          ls_article-created_at = lv_now.
          ls_article-local_last_changed_by = lv_user.
          ls_article-local_last_changed_at = lv_now.
          ls_article-last_changed_at = lv_now.

          " Vorhandene Artikel nicht ueberschreiben.
          INSERT zcs01_article FROM @ls_article.
          IF sy-subrc <> 0.
            lv_skipped += 1.
            CONTINUE.
          ENDIF.

          ls_text-itemid = ls_article-itemid.
          ls_text-language = 'D'.

          " Kurztext fuer Bestellpositionen, Originalname fuer Artikeltexte.
          IF strlen( lv_name ) > 30.
            ls_text-description = substring( val = lv_name len = 27 ) && '...'.
          ELSE.
            ls_text-description = lv_name.
          ENDIF.
          ls_text-description_long = lv_name.
          ls_text-created_by = lv_user.
          ls_text-created_at = lv_now.
          ls_text-local_last_changed_by = lv_user.
          ls_text-local_last_changed_at = lv_now.
          ls_text-last_changed_at = lv_now.

          INSERT zcs01_articlet FROM @ls_text.
          IF sy-subrc <> 0.
            ROLLBACK WORK.
            out->write( |Import abgebrochen: Artikeltext { lv_id } existiert bereits.| ).
            RETURN.
          ENDIF.

          lv_inserted += 1.
          lv_texts += 1.

        ENDLOOP.

        COMMIT WORK.
        out->write( |CSV-Produkte: { lines( lt_source ) }| ).
        out->write( |Artikel eingefuegt: { lv_inserted }| ).
        out->write( |DE-Artikeltexte eingefuegt: { lv_texts }| ).
        out->write( |Vorhandene Artikel uebersprungen: { lv_skipped }| ).

      CATCH cx_root INTO DATA(lx_error).
        ROLLBACK WORK.
        out->write( |Import abgebrochen: { lx_error->get_text( ) }| ).
    ENDTRY.

  ENDMETHOD.

ENDCLASS.

