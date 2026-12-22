
CLASS zcx_cs1_import_01 DEFINITION
  PUBLIC
  INHERITING FROM cx_static_check
  FINAL
  CREATE PUBLIC.

  PUBLIC SECTION.

    INTERFACES if_t100_message.
    INTERFACES if_t100_dyn_msg.

    " Informationen zum fehlerhaften Datensatz

    DATA mv_field   TYPE string READ-ONLY.
    DATA mv_value   TYPE string READ-ONLY.
    DATA mv_message TYPE string READ-ONLY.

    METHODS constructor
      IMPORTING
        !textid     LIKE if_t100_message=>t100key OPTIONAL
        !previous   LIKE previous OPTIONAL
        !iv_field   TYPE string OPTIONAL
        !iv_value   TYPE string OPTIONAL
        !iv_message TYPE string OPTIONAL.

  PROTECTED SECTION.
  PRIVATE SECTION.

ENDCLASS.

**********************************************************************

CLASS zcx_cs1_import_01 IMPLEMENTATION.

  METHOD constructor ##ADT_SUPPRESS_GENERATION.
    super->constructor(
      previous = previous
    ).
    CLEAR me->textid.
    IF textid IS INITIAL.
      if_t100_message~t100key =
        if_t100_message=>default_textid.
    ELSE.
      if_t100_message~t100key = textid.
    ENDIF.

    " Zusätzliche Fehlerdetails speichern
    mv_field   = iv_field.
    mv_value   = iv_value.
    mv_message = iv_message.

  ENDMETHOD.

ENDCLASS.

