CLASS zcl_cs01_article_text_en DEFINITION
  PUBLIC FINAL CREATE PUBLIC.
  PUBLIC SECTION.
    INTERFACES if_oo_adt_classrun.
ENDCLASS.

CLASS zcl_cs01_article_text_en IMPLEMENTATION.
  METHOD if_oo_adt_classrun~main.
    " Zuerst nur pruefen; zum Import auf abap_false setzen.
    CONSTANTS lc_test TYPE abap_bool VALUE abap_true.

    DATA lt_texts TYPE STANDARD TABLE OF zcs01_articlet WITH EMPTY KEY.
    DATA lt_new   TYPE STANDARD TABLE OF zcs01_articlet WITH EMPTY KEY.
    DATA lv_now   TYPE timestampl.
    DATA lv_existing TYPE i.
    DATA lv_missing  TYPE i.

    " Englische Artikeltexte (Sprache E)
    lt_texts = VALUE #(
      ( itemid = 'P004' language = 'E'
        description = 'Rechargeable battery'
        description_long = 'Rechargeable battery' )
      ( itemid = 'P067' language = 'E'
        description = 'CageR waterproof box for co...'
        description_long = 'CageR waterproof box for controller/mobile phone/etc.' )
      ( itemid = 'P068' language = 'E'
        description = 'Aluminium bottle holder'
        description_long = 'Aluminium bottle holder' )
      ( itemid = 'P069' language = 'E'
        description = 'Active precharge circuit'
        description_long = 'Active precharge circuit' )
      ( itemid = 'P070' language = 'E'
        description = 'Watts Up (wattmeter)'
        description_long = 'Watts Up (wattmeter)' )
      ( itemid = 'P071' language = 'E'
        description = 'Value kit: Linergy Watts Up...'
        description_long = 'Value kit: Linergy Watts Up (wattmeter) - 11.1 V 2100 mAh auxiliary battery - charger' )
      ( itemid = 'P072' language = 'E'
        description = 'Undervoltage protection cir...'
        description_long = 'Undervoltage protection circuit 12-48 V 40 A' )
      ( itemid = 'P073' language = 'E'
        description = 'Plastic connector for indiv...'
        description_long = 'Plastic connector for individual Headway 38120/38140 cells' )
      ( itemid = 'P074' language = 'E'
        description = 'Plastic connector for indiv...'
        description_long = 'Plastic connector for individual Headway 40160 cells' )
      ( itemid = 'P075' language = 'E'
        description = '2-way metal connector for i...'
        description_long = '2-way metal connector for individual Headway 38120, 38140 cells' )
      ( itemid = 'P076' language = 'E'
        description = '2-way metal connector for i...'
        description_long = '2-way metal connector for individual Headway 40160 cells' )
      ( itemid = 'P077' language = 'E'
        description = '4-way metal connector for i...'
        description_long = '4-way metal connector for individual Headway 38120, 38140 cells' )
      ( itemid = 'P078' language = 'E'
        description = '4-way metal connector for i...'
        description_long = '4-way metal connector for individual Headway 40160 cells' )
      ( itemid = 'P079' language = 'E'
        description = 'Hilumin strip (nickel strip...'
        description_long = 'Hilumin strip (nickel strip) 10 mm x 0.15 mm (1 m) for soldering and spot welding' )
      ( itemid = 'P080' language = 'E'
        description = 'Hilumin strip (nickel strip...'
        description_long = 'Hilumin strip (nickel strip) 10 mm x 0.15 mm (50 pcs, 26 mm each) for soldering and spot welding' )
      ( itemid = 'P081' language = 'E'
        description = 'Hilumin strip (nickel strip...'
        description_long = 'Hilumin strip (nickel strip) 10 mm x 0.15 mm (50 pcs, 39 mm each) for soldering and spot welding' )
      ( itemid = 'P082' language = 'E'
        description = 'Stamped welding strip for 1...'
        description_long = 'Stamped welding strip for 12 x 18650 cells, 0.1 mm, 1 kg (1 kg approx. 270 pcs)' )
      ( itemid = 'P083' language = 'E'
        description = 'Silicone cable 1.5 mm²/AWG...'
        description_long = 'Silicone cable 1.5 mm²/AWG 18 - red, 1 m' )
      ( itemid = 'P084' language = 'E'
        description = 'Silicone cable 1.5 mm²/AWG...'
        description_long = 'Silicone cable 1.5 mm²/AWG 18 - black, 1 m' )
      ( itemid = 'P085' language = 'E'
        description = 'Silicone cable 2.5 mm²/AWG...'
        description_long = 'Silicone cable 2.5 mm²/AWG 14 - red, 1 m' )
      ( itemid = 'P086' language = 'E'
        description = 'Silicone cable 2.5 mm²/AWG...'
        description_long = 'Silicone cable 2.5 mm²/AWG 14 - black, 1 m' )
      ( itemid = 'P087' language = 'E'
        description = 'Silicone cable 4 mm²/AWG 12...'
        description_long = 'Silicone cable 4 mm²/AWG 12 - red, 1 m' )
      ( itemid = 'P088' language = 'E'
        description = 'Silicone cable 4 mm²/AWG 12...'
        description_long = 'Silicone cable 4 mm²/AWG 12 - black, 1 m' )
      ( itemid = 'P089' language = 'E'
        description = 'Silicone cable 6 mm²/AWG 10...'
        description_long = 'Silicone cable 6 mm²/AWG 10 - red, 1 m' )
      ( itemid = 'P090' language = 'E'
        description = 'Silicone cable 6 mm²/AWG 10...'
        description_long = 'Silicone cable 6 mm²/AWG 10 - black, 1 m' )
      ( itemid = 'P091' language = 'E'
        description = 'Silicone cable 8 mm²/AWG 9...'
        description_long = 'Silicone cable 8 mm²/AWG 9 - red, 1 m' )
      ( itemid = 'P092' language = 'E'
        description = 'Silicone cable 8 mm²/AWG 9...'
        description_long = 'Silicone cable 8 mm²/AWG 9 - black, 1 m' )
      ( itemid = 'P093' language = 'E'
        description = 'Silicone cable 10 mm²/AWG 8...'
        description_long = 'Silicone cable 10 mm²/AWG 8 - red, 1 m' )
      ( itemid = 'P094' language = 'E'
        description = 'Silicone cable 10 mm²/AWG 8...'
        description_long = 'Silicone cable 10 mm²/AWG 8 - black, 1 m' )
      ( itemid = 'P095' language = 'E'
        description = 'Cable 20 mm²/AWG 4 - red, 1...'
        description_long = 'Cable 20 mm²/AWG 4 - red, 1 m with PVC sheath' )
      ( itemid = 'P096' language = 'E'
        description = 'Cable 20 mm²/AWG 4 - black,...'
        description_long = 'Cable 20 mm²/AWG 4 - black, 1 m with PVC sheath' )
      ( itemid = 'P097' language = 'E'
        description = 'Cable 30 mm²/AWG 2 - red, 1...'
        description_long = 'Cable 30 mm²/AWG 2 - red, 1 m with PVC sheath' )
      ( itemid = 'P098' language = 'E'
        description = 'Cable 30 mm²/AWG 2 - black,...'
        description_long = 'Cable 30 mm²/AWG 2 - black, 1 m with PVC sheath' )
      ( itemid = 'P099' language = 'E'
        description = 'XHR 3-pin cable (2s) for BM...'
        description_long = 'XHR 3-pin cable (2s) for BMS/balancer connection' )
      ( itemid = 'P100' language = 'E'
        description = 'XHR 4-pin cable (3s) for BM...'
        description_long = 'XHR 4-pin cable (3s) for BMS/balancer connection' )
      ( itemid = 'P101' language = 'E'
        description = 'XHR 5-pin cable (4s) for BM...'
        description_long = 'XHR 5-pin cable (4s) for BMS/balancer connection' )
      ( itemid = 'P102' language = 'E'
        description = 'XHR 6-pin cable (5s) for BM...'
        description_long = 'XHR 6-pin cable (5s) for BMS/balancer connection' )
      ( itemid = 'P103' language = 'E'
        description = 'XHR 7-pin cable (6s) for BM...'
        description_long = 'XHR 7-pin cable (6s) for BMS/balancer connection' )
      ( itemid = 'P104' language = 'E'
        description = 'XHR 8-pin cable (7s) for BM...'
        description_long = 'XHR 8-pin cable (7s) for BMS/balancer connection' )
      ( itemid = 'P105' language = 'E'
        description = 'XHR 9-pin cable (8s) for BM...'
        description_long = 'XHR 9-pin cable (8s) for BMS/balancer connection' )
      ( itemid = 'P106' language = 'E'
        description = 'XHR 10-pin cable (9s) for B...'
        description_long = 'XHR 10-pin cable (9s) for BMS/balancer connection' )
      ( itemid = 'P107' language = 'E'
        description = 'XHR 11-pin cable (10s) for...'
        description_long = 'XHR 11-pin cable (10s) for BMS/balancer connection' )
      ( itemid = 'P108' language = 'E'
        description = 'XHR 12-pin cable (11s) for...'
        description_long = 'XHR 12-pin cable (11s) for BMS/balancer connection' )
      ( itemid = 'P109' language = 'E'
        description = 'XHR 13-pin cable (12s) for...'
        description_long = 'XHR 13-pin cable (12s) for BMS/balancer connection' )
      ( itemid = 'P110' language = 'E'
        description = 'XHR 14-pin cable (13s) for...'
        description_long = 'XHR 14-pin cable (13s) for BMS/balancer connection' )
      ( itemid = 'P111' language = 'E'
        description = 'XHR 15-pin cable (14s) for...'
        description_long = 'XHR 15-pin cable (14s) for BMS/balancer connection' )
      ( itemid = 'P112' language = 'E'
        description = 'XHR 16-pin cable (15s) for...'
        description_long = 'XHR 16-pin cable (15s) for BMS/balancer connection' )
      ( itemid = 'P113' language = 'E'
        description = 'XHR 17-pin cable (16s) for...'
        description_long = 'XHR 17-pin cable (16s) for BMS/balancer connection' )
      ( itemid = 'P114' language = 'E'
        description = 'Crimping tool for Anderson...'
        description_long = 'Crimping tool for Anderson Power Poles 15 A and 30 A' )
      ( itemid = 'P115' language = 'E'
        description = 'Crimping tool for Anderson...'
        description_long = 'Crimping tool for Anderson Power Poles 15 A, 30 A and 45 A' )
      ( itemid = 'P116' language = 'E'
        description = 'Crimping tool for Anderson...'
        description_long = 'Crimping tool for Anderson Power Poles 50 A and 75 A' )
      ( itemid = 'P117' language = 'E'
        description = 'Metal pin and contact inser...'
        description_long = 'Metal pin and contact insertion/removal tool' )
      ( itemid = 'P118' language = 'E'
        description = 'VarioLine pedelec/e-bike co...'
        description_long = 'VarioLine pedelec/e-bike conversion kit 250 W 20"-28" (128 mm), front wheel, 20 km/h' )
      ( itemid = 'P119' language = 'E'
        description = 'VarioLine pedelec/e-bike co...'
        description_long = 'VarioLine pedelec/e-bike conversion kit 250 W 20"-28" (128 mm), front wheel, 26 km/h' )
      ( itemid = 'P120' language = 'E'
        description = 'EasyLine pedelec/e-bike con...'
        description_long = 'EasyLine pedelec/e-bike conversion kit 250 W 20"-28" (128 mm), front wheel, 26 km/h' )
      ( itemid = 'P121' language = 'E'
        description = 'EasyLine pedelec/e-bike con...'
        description_long = 'EasyLine pedelec/e-bike conversion kit 250 W 20"-28" (128 mm), front wheel, 20 km/h' )
      ( itemid = 'P122' language = 'E'
        description = 'VarioLine pedelec/e-bike co...'
        description_long = 'VarioLine pedelec/e-bike conversion kit 250 W 20"-28" (128 mm), rear wheel, 20 km/h' )
      ( itemid = 'P123' language = 'E'
        description = 'VarioLine pedelec/e-bike co...'
        description_long = 'VarioLine pedelec/e-bike conversion kit 250 W 20"-28" (128 mm), rear wheel, 26 km/h' )
      ( itemid = 'P124' language = 'E'
        description = 'EasyLine pedelec/e-bike con...'
        description_long = 'EasyLine pedelec/e-bike conversion kit 250 W 20"-28" (128 mm), rear wheel, 20 km/h' )
      ( itemid = 'P125' language = 'E'
        description = 'EasyLine pedelec/e-bike con...'
        description_long = 'EasyLine pedelec/e-bike conversion kit 250 W 20"-28" (128 mm), rear wheel, 26 km/h' )
      ( itemid = 'P126' language = 'E'
        description = 'VarioLine controller 14 A 3...'
        description_long = 'VarioLine controller 14 A 36 V/48 V (with Hall sensor connection)' )
      ( itemid = 'P127' language = 'E'
        description = 'VarioLine controller 14 A 3...'
        description_long = 'VarioLine controller 14 A 36 V/48 V (without Hall sensor connection)' )
      ( itemid = 'P128' language = 'E'
        description = 'VarioLine controller 17 A 3...'
        description_long = 'VarioLine controller 17 A 36 V/48 V (with Hall sensor connection)' )
      ( itemid = 'P129' language = 'E'
        description = 'VarioLine controller 17 A 3...'
        description_long = 'VarioLine controller 17 A 36 V/48 V (without Hall sensor connection)' )
      ( itemid = 'P130' language = 'E'
        description = 'VarioLine controller 20 A 3...'
        description_long = 'VarioLine controller 20 A 36 V/48 V (with Hall sensor connection)' )
      ( itemid = 'P131' language = 'E'
        description = 'VarioLine controller 20 A 3...'
        description_long = 'VarioLine controller 20 A 36 V/48 V (without Hall sensor connection)' )
      ( itemid = 'P132' language = 'E'
        description = 'VarioLine controller 30 A 3...'
        description_long = 'VarioLine controller 30 A 36 V/48 V (with Hall sensor connection)' )
      ( itemid = 'P133' language = 'E'
        description = 'EasyLine controller 15 A 36...'
        description_long = 'EasyLine controller 15 A 36 V, complete' )
      ( itemid = 'P134' language = 'E'
        description = 'VarioLine thumb throttle wi...'
        description_long = 'VarioLine thumb throttle with cruise control and battery level indicator' )
      ( itemid = 'P135' language = 'E'
        description = 'VarioLine twist throttle wi...'
        description_long = 'VarioLine twist throttle with cruise control and battery level indicator' )
      ( itemid = 'P136' language = 'E'
        description = 'VarioLine 3-position switch'
        description_long = 'VarioLine 3-position switch' )
      ( itemid = 'P137' language = 'E'
        description = 'VarioLine 2 brakes with cut...'
        description_long = 'VarioLine 2 brakes with cutoff contact' )
      ( itemid = 'P138' language = 'E'
        description = 'VarioLine pedelec sensor wi...'
        description_long = 'VarioLine pedelec sensor with magnetic disc' )
      ( itemid = 'P139' language = 'E'
        description = '7-speed screw-on freewheel'
        description_long = '7-speed screw-on freewheel' )
      ( itemid = 'P140' language = 'E'
        description = '8-speed screw-on freewheel'
        description_long = '8-speed screw-on freewheel' )
      ( itemid = 'P141' language = 'E'
        description = '9-speed screw-on freewheel'
        description_long = '9-speed screw-on freewheel' )
      ( itemid = 'P144' language = 'E'
        description = 'ACS 128 mm 250 W bicycle mo...'
        description_long = 'ACS 128 mm 250 W bicycle motor, laced into wheel, 26 km/h (rear wheel)' )
      ( itemid = 'P145' language = 'E'
        description = 'ACS 128 mm 250 W bicycle mo...'
        description_long = 'ACS 128 mm 250 W bicycle motor, unlaced (front wheel)' )
      ( itemid = 'P147' language = 'E'
        description = 'ACS 205 mm motor 250-1500 W...'
        description_long = 'ACS 205 mm motor 250-1500 W 20"-28" 26 km/h (rear wheel)' )
      ( itemid = 'P148' language = 'E'
        description = 'ACS 205 mm motor 250-1500 W...'
        description_long = 'ACS 205 mm motor 250-1500 W 20"-28" 33 km/h (rear wheel)' )
      ( itemid = 'P149' language = 'E'
        description = 'ACS 205 mm motor 250-1500 W...'
        description_long = 'ACS 205 mm motor 250-1500 W 20"-28" 26 km/h (front wheel)' )
      ( itemid = 'P150' language = 'E'
        description = 'ACS 205 mm motor 250-1500 W...'
        description_long = 'ACS 205 mm motor 250-1500 W 20"-28" 33 km/h (front wheel)' )

    ).

    " Nur fehlende Texte fuer vorhandene Artikel vorbereiten.
    SELECT FROM zcs01_article
      FIELDS itemid
      INTO TABLE @DATA(lt_articles).

    SELECT FROM zcs01_articlet
      FIELDS itemid
      WHERE language = 'E'
      INTO TABLE @DATA(lt_existing).

    GET TIME STAMP FIELD lv_now.
    DATA(lv_user) = cl_abap_context_info=>get_user_technical_name( ).

    LOOP AT lt_texts INTO DATA(ls_text).
      IF NOT line_exists( lt_articles[ itemid = ls_text-itemid ] ).
        lv_missing += 1.
        out->write( |Artikel fehlt: { ls_text-itemid }| ).
        CONTINUE.
      ENDIF.

      IF line_exists( lt_existing[ itemid = ls_text-itemid ] ).
        lv_existing += 1.
        CONTINUE.
      ENDIF.

      ls_text-created_by            = lv_user.
      ls_text-created_at            = lv_now.
      ls_text-local_last_changed_by = lv_user.
      ls_text-local_last_changed_at = lv_now.
      ls_text-last_changed_at       = lv_now.
      APPEND ls_text TO lt_new.
    ENDLOOP.

    out->write( |Vorbereitete Texte: { lines( lt_new ) }| ).
    out->write( |Bereits vorhanden: { lv_existing }| ).
    out->write( |Fehlende Artikel: { lv_missing }| ).

    IF lv_missing > 0.
      out->write( 'Abbruch: Fehlende Artikel zuerst pruefen.' ).
      RETURN.
    ENDIF.

    IF lc_test = abap_true.
      out->write( 'Testlauf: Keine Daten gespeichert.' ).
      RETURN.
    ENDIF.

    IF lt_new IS INITIAL.
      out->write( 'Keine neuen Texte erforderlich.' ).
      RETURN.
    ENDIF.

    " Nur INSERT: Vorhandene Texte werden nicht ueberschrieben.
    INSERT zcs01_articlet FROM TABLE @lt_new ACCEPTING DUPLICATE KEYS.
    DATA(lv_inserted) = sy-dbcnt.
    COMMIT WORK.
    out->write( |Neu eingefuegt: { lv_inserted }| ).
  ENDMETHOD.
ENDCLASS.

