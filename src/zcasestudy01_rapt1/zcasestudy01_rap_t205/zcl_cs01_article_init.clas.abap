CLASS zcl_cs01_article_init DEFINITION
  PUBLIC
  FINAL
  CREATE PUBLIC.

  PUBLIC SECTION.
    INTERFACES if_oo_adt_classrun.

ENDCLASS.


CLASS zcl_cs01_article_init IMPLEMENTATION.

  METHOD if_oo_adt_classrun~main.

    DATA lt_articles TYPE TABLE OF zcs01_article
      WITH EMPTY KEY.

    DATA lt_texts TYPE TABLE OF zcs01_articlet
      WITH EMPTY KEY.

    " Artikelstammdaten

    lt_articles = VALUE #(
      ( itemid   = 'A001'
        brand    = 'Bosch'
        model    = 'S4'
        price    = '119.90'
        currency = 'EUR'
        unit     = 'ST'
        active   = abap_true )

      ( itemid   = 'A002'
        brand    = 'Continental'
        model    = 'PremiumContact'
        price    = '89.90'
        currency = 'EUR'
        unit     = 'ST'
        active   = abap_true )

      ( itemid   = 'A003'
        brand    = 'MANN-FILTER'
        model    = 'W 712'
        price    = '15.50'
        currency = 'EUR'
        unit     = 'ST'
        active   = abap_true )
    ).

    " Sprachabhängige Artikeltexte

    lt_texts = VALUE #(
      ( itemid = 'A001' language = 'D'
        description = 'Autobatterie' )

      ( itemid = 'A001' language = 'E'
        description = 'Car battery' )

      ( itemid = 'A002' language = 'D'
        description = 'Sommerreifen' )

      ( itemid = 'A002' language = 'E'
        description = 'Summer tyre' )

      ( itemid = 'A003' language = 'D'
        description = 'Ölfilter' )

      ( itemid = 'A003' language = 'E'
        description = 'Oil filter' )
    ).

    INSERT zcs01_article FROM TABLE @lt_articles
      ACCEPTING DUPLICATE KEYS.

    DATA(lv_articles) = sy-dbcnt.

    INSERT zcs01_articlet FROM TABLE @lt_texts
      ACCEPTING DUPLICATE KEYS.

    DATA(lv_texts) = sy-dbcnt.

    COMMIT WORK.

    out->write( |Artikel eingefügt: { lv_articles }| ).
    out->write( |Artikeltexte eingefügt: { lv_texts }| ).

  ENDMETHOD.

ENDCLASS.
