CLASS lhc_articletext DEFINITION INHERITING FROM cl_abap_behavior_handler.

  PRIVATE SECTION.

    METHODS deriveShortDescription FOR DETERMINE ON MODIFY
       keys FOR ArticleText~deriveShortDescription.

ENDCLASS.

CLASS lhc_articletext IMPLEMENTATION.

  METHOD deriveShortDescription.

    " Vollständige Artikelbezeichnung aus dem RAP-Puffer lesen.
    READ ENTITIES OF zr_cs01_article IN LOCAL MODE
      ENTITY ArticleText
      FIELDS ( DescriptionLong )
      WITH CORRESPONDING #( keys )
      RESULT DATA(lt_texts).

    " Vorhandene Kurzbezeichnungen bei leerem Langtext erhalten.
    DELETE lt_texts WHERE DescriptionLong IS INITIAL.

    IF lt_texts IS INITIAL.
      RETURN.
    ENDIF.

    " Kurzbezeichnung für Bestellpositionen automatisch erzeugen.
    MODIFY ENTITIES OF zr_cs01_article IN LOCAL MODE
      ENTITY ArticleText
      UPDATE FIELDS ( Description )
      WITH VALUE #( FOR ls_text IN lt_texts
        ( %tky = ls_text-%tky
          Description = CONV zitemdescriptiont1(
            ls_text-DescriptionLong ) ) ).

  ENDMETHOD.

ENDCLASS.

CLASS lhc_zr_cs01_article DEFINITION INHERITING FROM cl_abap_behavior_handler.
  PRIVATE SECTION.
    METHODS:
      get_global_authorizations FOR GLOBAL AUTHORIZATION
        IMPORTING
        REQUEST requested_authorizations FOR Article
        RESULT result.
ENDCLASS.

CLASS lhc_zr_cs01_article IMPLEMENTATION.
  METHOD get_global_authorizations.
  ENDMETHOD.
ENDCLASS.
