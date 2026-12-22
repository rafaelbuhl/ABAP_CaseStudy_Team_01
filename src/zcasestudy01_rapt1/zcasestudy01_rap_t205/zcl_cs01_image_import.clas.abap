CLASS zcl_cs01_image_import DEFINITION
  PUBLIC FINAL CREATE PUBLIC.

  PUBLIC SECTION.
    INTERFACES if_oo_adt_classrun.

  PRIVATE SECTION.
    TYPES:
      BEGIN OF ty_mapping,
        itemid    TYPE zcs01_article-itemid,
        model     TYPE zcs01_article-model,
        file_name TYPE string,
        mime_type TYPE zcs01_article-mime_type,
      END OF ty_mapping,
      tt_mapping TYPE STANDARD TABLE OF ty_mapping WITH EMPTY KEY.

    CONSTANTS:
      c_test_run TYPE abap_bool VALUE abap_false,
      c_zip_name TYPE zcs01_img_upload-file_name VALUE 'Images.zip',
      c_zip_size TYPE i VALUE 2094065,
      c_zip_crc  TYPE i VALUE -2088123108.

    METHODS get_mapping RETURNING VALUE(rt_mapping) TYPE tt_mapping.
ENDCLASS.


CLASS zcl_cs01_image_import IMPLEMENTATION.

  METHOD get_mapping.
    " Artikel-ID, Hersteller-Nr. und Hauptbild aus artikelexport(3).csv.
    " P004 hat kein Hauptbild; nicht zugeordnete ZIP-Dateien bleiben ungenutzt.
    rt_mapping = VALUE #(
      ( itemid = 'P067' model = '735B9'
        file_name = 'cager1.jpg' mime_type = 'image/jpeg' )
      ( itemid = 'P068' model = 'A3F39'
        file_name = 'flaschenhalter.jpg' mime_type = 'image/jpeg' )
      ( itemid = 'P069' model = '14BFA'
        file_name = 'aktive_vorladeschaltung.jpg' mime_type = 'image/jpeg' )
      ( itemid = 'P070' model = '7CBBC'
        file_name = 'wattsup.jpg' mime_type = 'image/jpeg' )
      ( itemid = 'P071' model = 'E2C42'
        file_name = 'linergy_wattmeter_71_0.jpg' mime_type = 'image/jpeg' )
      ( itemid = 'P072' model = '32BB9'
        file_name = 'unterspannungsschutz.jpg' mime_type = 'image/jpeg' )
      ( itemid = 'P073' model = 'D2DDE'
        file_name = 'halter_orange.jpg' mime_type = 'image/jpeg' )
      ( itemid = 'P074' model = 'AD61A'
        file_name = 'kunststofhalter_headway.jpg' mime_type = 'image/jpeg' )
      ( itemid = 'P075' model = 'D09BF'
        file_name = 'verbinder_2-fach_75_0.jpg' mime_type = 'image/jpeg' )
      ( itemid = 'P076' model = 'FBD79'
        file_name = 'verbinder_2-fach.jpg' mime_type = 'image/jpeg' )
      ( itemid = 'P077' model = '28DD2'
        file_name = 'verbinder_4_fach.jpg' mime_type = 'image/jpeg' )
      ( itemid = 'P078' model = '35F4A'
        file_name = 'verbinder_4_fach_78_0.jpg' mime_type = 'image/jpeg' )
      ( itemid = 'P079' model = 'D1FE1'
        file_name = 'hiluminband_auf_rolle.jpg' mime_type = 'image/jpeg' )
      ( itemid = 'P080' model = 'F033A'
        file_name = 'hiluminband_80_0.jpg' mime_type = 'image/jpeg' )
      ( itemid = 'P081' model = '43EC5'
        file_name = 'hiluminband.jpg' mime_type = 'image/jpeg' )
      ( itemid = 'P082' model = '9778D'
        file_name = 'Hilumin Band 12x.png' mime_type = 'image/png' )
      ( itemid = 'P083' model = 'FE9FC'
        file_name = 'silikonlitze_rot.jpg' mime_type = 'image/jpeg' )
      ( itemid = 'P084' model = '68D30'
        file_name = 'silikonlitze_schwarz.jpg' mime_type = 'image/jpeg' )
      ( itemid = 'P085' model = '3EF81'
        file_name = 'silikonlitze_rot_85_0.jpg' mime_type = 'image/jpeg' )
      ( itemid = 'P086' model = '93DB8'
        file_name = 'silikonlitze_schwarz_86_0.jpg' mime_type = 'image/jpeg' )
      ( itemid = 'P087' model = 'C7E12'
        file_name = 'silikonlitze_rot_87_0.jpg' mime_type = 'image/jpeg' )
      ( itemid = 'P088' model = '2A38A'
        file_name = 'silikonlitze_schwarz_88_0.jpg' mime_type = 'image/jpeg' )
      ( itemid = 'P089' model = '76479'
        file_name = 'silikonlitze_rot_89_0.jpg' mime_type = 'image/jpeg' )
      ( itemid = 'P090' model = '86139'
        file_name = 'silikonlitze_schwarz_90_0.jpg' mime_type = 'image/jpeg' )
      ( itemid = 'P091' model = '54229'
        file_name = 'silikonlitze_rot_91_0.jpg' mime_type = 'image/jpeg' )
      ( itemid = 'P092' model = '92CC2'
        file_name = 'silikonlitze_schwarz_92_0.jpg' mime_type = 'image/jpeg' )
      ( itemid = 'P093' model = '98DCE'
        file_name = 'silikonlitze_rot_91_0_0.jpg' mime_type = 'image/jpeg' )
      ( itemid = 'P094' model = 'F4B9E'
        file_name = 'silikonlitze_schwarz_92_0_0.jpg' mime_type = 'image/jpeg' )
      ( itemid = 'P095' model = '812B4'
        file_name = 'silikonlitze_dick_rot_95_0.jpg' mime_type = 'image/jpeg' )
      ( itemid = 'P096' model = '26657'
        file_name = 'silikonlitze_dick_schwarz_96_0.jpg' mime_type = 'image/jpeg' )
      ( itemid = 'P097' model = 'E2EF5'
        file_name = 'silikonlitze_dick_rot_97_0.jpg' mime_type = 'image/jpeg' )
      ( itemid = 'P098' model = 'ED3D2'
        file_name = 'silikonlitze_dick_schwarz_98_0.jpg' mime_type = 'image/jpeg' )
      ( itemid = 'P099' model = 'AC627'
        file_name = 'balancer_kabel.jpg' mime_type = 'image/jpeg' )
      ( itemid = 'P100' model = 'F8991'
        file_name = 'balancer_kabel_100_0.jpg' mime_type = 'image/jpeg' )
      ( itemid = 'P101' model = '38B3E'
        file_name = 'balancer_kabel_101_0.jpg' mime_type = 'image/jpeg' )
      ( itemid = 'P102' model = 'EC895'
        file_name = 'balancer_kabel_102_0.jpg' mime_type = 'image/jpeg' )
      ( itemid = 'P103' model = '6974C'
        file_name = 'balancer_kabel_103_0.jpg' mime_type = 'image/jpeg' )
      ( itemid = 'P104' model = 'C9E10'
        file_name = 'balancer_kabel_104_0.jpg' mime_type = 'image/jpeg' )
      ( itemid = 'P105' model = '65B9E'
        file_name = 'balancer_kabel_105_0.jpg' mime_type = 'image/jpeg' )
      ( itemid = 'P106' model = 'F0935'
        file_name = 'balancer_kabel_106_0.jpg' mime_type = 'image/jpeg' )
      ( itemid = 'P107' model = 'A97DA'
        file_name = 'balancer_kabel_107_0.jpg' mime_type = 'image/jpeg' )
      ( itemid = 'P108' model = 'A3C65'
        file_name = 'balancer_kabel_108_0.jpg' mime_type = 'image/jpeg' )
      ( itemid = 'P109' model = '2723D'
        file_name = 'balancer_kabel_109_0.jpg' mime_type = 'image/jpeg' )
      ( itemid = 'P110' model = '5F93F'
        file_name = 'balancer_kabel_110_0.jpg' mime_type = 'image/jpeg' )
      ( itemid = 'P111' model = '698D5'
        file_name = 'balancer_kabel_111_0.jpg' mime_type = 'image/jpeg' )
      ( itemid = 'P112' model = '7F6FF'
        file_name = 'balancer_kabel_112_0.jpg' mime_type = 'image/jpeg' )
      ( itemid = 'P113' model = '73278'
        file_name = 'balancer_kabel_113_0.jpg' mime_type = 'image/jpeg' )
      ( itemid = 'P114' model = '5FD0B'
        file_name = 'crimp-zange_fuer_15a_und_30a_anderson_power_poles_.jpg' mime_type = 'image/jpeg' )
      ( itemid = 'P115' model = '2B449'
        file_name = 'crimpzange_fuer_anderson_powerpoles_15a_30a_und_45a.jpg' mime_type = 'image/jpeg' )
      ( itemid = 'P116' model = 'C4514'
        file_name = 'crimpzange_fuer_anderson_powerpoles_50a_und_75a.jpg' mime_type = 'image/jpeg' )
      ( itemid = 'P117' model = 'EB160'
        file_name = 'metallpin_und_kontakt_einschieber_entferner.jpg' mime_type = 'image/jpeg' )
      ( itemid = 'P118' model = '5EF05'
        file_name = 'umbausatz_acs.jpg' mime_type = 'image/jpeg' )
      ( itemid = 'P119' model = '07E1C'
        file_name = 'umbausatz_acs_119_0.jpg' mime_type = 'image/jpeg' )
      ( itemid = 'P120' model = 'DA4FB'
        file_name = 'acs_250w_led_120_0.jpg' mime_type = 'image/jpeg' )
      ( itemid = 'P121' model = '4C56F'
        file_name = 'acs_250w_led.jpg' mime_type = 'image/jpeg' )
      ( itemid = 'P122' model = 'A0A08'
        file_name = 'umbausatz_acs_122_0.jpg' mime_type = 'image/jpeg' )
      ( itemid = 'P123' model = '202CB'
        file_name = 'umbausatz_acs_123_0.jpg' mime_type = 'image/jpeg' )
      ( itemid = 'P124' model = 'C8FFE'
        file_name = 'acs_250w_led_124_0.jpg' mime_type = 'image/jpeg' )
      ( itemid = 'P125' model = '3DEF1'
        file_name = 'acs_250w_led_125_0.jpg' mime_type = 'image/jpeg' )
      ( itemid = 'P126' model = '06905'
        file_name = 'varioline_14a.jpg' mime_type = 'image/jpeg' )
      ( itemid = 'P127' model = 'EC5DE'
        file_name = 'varioline_14a_127_0.jpg' mime_type = 'image/jpeg' )
      ( itemid = 'P128' model = '76DC6'
        file_name = 'varioline_17a.jpg' mime_type = 'image/jpeg' )
      ( itemid = 'P129' model = 'D1F49'
        file_name = 'varioline_17a_129_0.jpg' mime_type = 'image/jpeg' )
      ( itemid = 'P130' model = '9B861'
        file_name = 'varioline_22a.jpg' mime_type = 'image/jpeg' )
      ( itemid = 'P131' model = '1AFA3'
        file_name = 'varioline_22a_131_0.jpg' mime_type = 'image/jpeg' )
      ( itemid = 'P132' model = '65DED'
        file_name = 'varioline_30a.jpg' mime_type = 'image/jpeg' )
      ( itemid = 'P133' model = '9FC3D'
        file_name = 'easyline_15a.jpg' mime_type = 'image/jpeg' )
      ( itemid = 'P134' model = '02522'
        file_name = 'st1.jpg' mime_type = 'image/jpeg' )
      ( itemid = 'P135' model = '7F1DE'
        file_name = 'thrt.jpg' mime_type = 'image/jpeg' )
      ( itemid = 'P136' model = '42A0E'
        file_name = 'st2_136_0.jpg' mime_type = 'image/jpeg' )
      ( itemid = 'P137' model = '3988C'
        file_name = 'bremshebel.jpg' mime_type = 'image/jpeg' )
      ( itemid = 'P138' model = '013D4'
        file_name = 'ksset.jpg' mime_type = 'image/jpeg' )
      ( itemid = 'P139' model = 'E00DA'
        file_name = 'schraubkranz_7fach.jpg' mime_type = 'image/jpeg' )
      ( itemid = 'P140' model = '13859'
        file_name = 'schraubkranz_8fach.jpg' mime_type = 'image/jpeg' )
      ( itemid = 'P141' model = '0F28B'
        file_name = 'schraubkranz_9fach.jpg' mime_type = 'image/jpeg' )
      ( itemid = 'P144' model = '0A09C'
        file_name = 'umbausatz_acs_144_0.jpg' mime_type = 'image/jpeg' )
      ( itemid = 'P145' model = '2B24D'
        file_name = 'umbausatz_acs_145_0.jpg' mime_type = 'image/jpeg' )
      ( itemid = 'P147' model = '8D5E9'
        file_name = 'acs_motor205_147_0.jpg' mime_type = 'image/jpeg' )
      ( itemid = 'P148' model = '47D1E'
        file_name = 'acs_motor205_148_0.jpg' mime_type = 'image/jpeg' )
      ( itemid = 'P149' model = 'F2217'
        file_name = 'acs_motor205.jpg' mime_type = 'image/jpeg' )
      ( itemid = 'P150' model = '7EF60'
        file_name = 'acs_motor205_150_0.jpg' mime_type = 'image/jpeg' )
    ).
  ENDMETHOD.


  METHOD if_oo_adt_classrun~main.
    DATA(lt_mapping) = get_mapping( ).
    DATA lt_update TYPE TABLE FOR UPDATE zr_cs01_article.
    DATA lv_content TYPE xstring.
    DATA lv_skipped TYPE i.

    " Nur die eigene, gespeicherte Importdatei verwenden.
    " Bei mehreren passenden Uploads keine Datei automatisch auswaehlen.
    SELECT zip_data, mime_type
      FROM zcs01_img_upload
      WHERE created_by = @sy-uname
        AND file_name = @c_zip_name
      INTO TABLE @DATA(lt_uploads)
      UP TO 2 ROWS.

    IF lines( lt_uploads ) <> 1.
      out->write( 'Abbruch: Genau eine eigene Datei Images.zip wird benoetigt.' ).
      RETURN.
    ENDIF.

    DATA(ls_upload) = lt_uploads[ 1 ].

    " Archiv mit dem bereitgestellten Original abgleichen.
    " Die feste Pruefsumme verhindert eine falsche Bildzuordnung.
    IF xstrlen( ls_upload-zip_data ) <> c_zip_size OR
       cl_abap_zip=>crc32( content = ls_upload-zip_data ) <> c_zip_crc.
      out->write( 'Abbruch: Die ZIP-Datei stimmt nicht mit dem Original ueberein.' ).
      out->write( |Dateigroesse: { xstrlen( ls_upload-zip_data ) } Bytes| ).
      RETURN.
    ENDIF.

    " ZIP-Datei im Arbeitsspeicher oeffnen, nicht ins Dateisystem entpacken.
    DATA(lo_zip) = NEW cl_abap_zip( ).
    lo_zip->load(
      EXPORTING zip = ls_upload-zip_data
      EXCEPTIONS zip_parse_error = 1 OTHERS = 2 ).
    IF sy-subrc <> 0.
      out->write( 'Abbruch: ZIP-Datei kann nicht gelesen werden.' ).
      RETURN.
    ENDIF.

    out->write( |ZIP-Dateien: { lines( lo_zip->files ) }| ).
    out->write( |CSV-Bildzuordnungen: { lines( lt_mapping ) }| ).

    " Nur aktive Artikel ueber RAP lesen und ihre Identitaet pruefen.
    READ ENTITY zr_cs01_article
      FIELDS ( Brand Model ImageData FileName )
      WITH VALUE #( FOR ls_map IN lt_mapping
        ( Itemid = ls_map-itemid %is_draft = if_abap_behv=>mk-off ) )
      RESULT DATA(lt_articles)
      FAILED DATA(ls_read_failed)
      REPORTED DATA(ls_read_reported).

    IF ls_read_failed IS NOT INITIAL OR
       lines( lt_articles ) <> lines( lt_mapping ).
      out->write( 'Abbruch: Nicht alle Artikel konnten gelesen werden.' ).
      out->write( ls_read_failed ).
      out->write( ls_read_reported ).
      RETURN.
    ENDIF.

    " Alle Zuordnungen und Bilddaten pruefen, bevor etwas geaendert wird.
    LOOP AT lt_mapping INTO DATA(ls_mapping).
      READ TABLE lt_articles INTO DATA(ls_article)
        WITH KEY Itemid = ls_mapping-itemid.

      IF sy-subrc <> 0 OR ls_article-Brand <> 'Linergy' OR
         ls_article-Model <> ls_mapping-model.
        out->write( |Abbruch: Artikel/Modell passt nicht: { ls_mapping-itemid }| ).
        RETURN.
      ENDIF.

      " Vorhandene Produktbilder niemals ueberschreiben.
      IF ls_article-ImageData IS NOT INITIAL.
        lv_skipped += 1.
        out->write( |Uebersprungen: { ls_mapping-itemid } (Bild vorhanden: { ls_article-FileName })| ).
        CONTINUE.
      ENDIF.

      CLEAR lv_content.
      lo_zip->get(
        EXPORTING name = ls_mapping-file_name
        IMPORTING content = lv_content
        EXCEPTIONS
          zip_index_error         = 1
          zip_decompression_error = 2
          OTHERS                  = 3 ).

      IF sy-subrc <> 0 OR lv_content IS INITIAL.
        out->write( |Abbruch: Bild nicht lesbar: { ls_mapping-file_name }| ).
        RETURN.
      ENDIF.

      " Nur die drei Bildfelder aendern, keine Stammdaten oder Artikeltexte.
      APPEND VALUE #(
        %tky     = ls_article-%tky
        ImageData = lv_content
        MimeType  = ls_mapping-mime_type
        FileName  = ls_mapping-file_name
      ) TO lt_update.
    ENDLOOP.

    out->write( |Bilder zum Import vorbereitet: { lines( lt_update ) }| ).
    out->write( |Vorhandene Bilder uebersprungen: { lv_skipped }| ).

    " Testlauf: alle Pruefungen ohne Datenbankaenderung ausfuehren.
    IF c_test_run = abap_true.
      out->write( 'TESTLAUF: Es wurden keine Daten geaendert.' ).
      RETURN.
    ENDIF.

    IF lt_update IS INITIAL.
      out->write( 'Keine neuen Bilder zu importieren.' ).
      RETURN.
    ENDIF.

    " RAP-EML statt direkter SQL-Aenderung: Sperren und Verhalten nutzen.
    MODIFY ENTITY zr_cs01_article
      UPDATE FIELDS ( ImageData MimeType FileName )
      WITH lt_update
      FAILED DATA(ls_failed)
      REPORTED DATA(ls_reported).

    IF ls_failed IS NOT INITIAL.
      ROLLBACK ENTITIES.
      out->write( 'Abbruch: RAP-Update fehlgeschlagen. Keine Bilder gespeichert.' ).
      out->write( ls_failed ).
      out->write( ls_reported ).
      RETURN.
    ENDIF.

    " Alle vorbereiteten Aenderungen gemeinsam speichern.
    COMMIT ENTITIES RESPONSE OF zr_cs01_article
      FAILED DATA(ls_commit_failed)
      REPORTED DATA(ls_commit_reported).

    IF sy-subrc <> 0 OR ls_commit_failed IS NOT INITIAL.
      ROLLBACK ENTITIES.
      out->write( 'Fehler beim Speichern der Bilder.' ).
      out->write( ls_commit_failed ).
      out->write( ls_commit_reported ).
      RETURN.
    ENDIF.

    out->write( |Erfolgreich importierte Bilder: { lines( lt_update ) }| ).
    out->write( |Vorhandene Bilder uebersprungen: { lv_skipped }| ).
  ENDMETHOD.

ENDCLASS.

