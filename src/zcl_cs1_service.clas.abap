
CLASS zcl_cs1_service DEFINITION
  PUBLIC
  FINAL
  CREATE PRIVATE.

  PUBLIC SECTION.

    " Factory-Methode zur Erzeugung der Service-Instanz
    CLASS-METHODS factory
      IMPORTING
        iv_use_default    TYPE abap_bool DEFAULT abap_false
      RETURNING
        VALUE(ro_service) TYPE REF TO zcl_cs1_service.

    " Konfigurationswert oder Standardwert ermitteln
    METHODS get_value
      IMPORTING
        iv_key          TYPE string
      RETURNING
        VALUE(rv_value) TYPE string.

    " E-Mail-Adresse anhand eines Regex prüfen
    METHODS check_email
      IMPORTING
        iv_email        TYPE csequence
      RETURNING
        VALUE(rv_valid) TYPE abap_bool
      RAISING
        cx_sy_invalid_regex
        cx_sy_regex_too_complex.

  PROTECTED SECTION.

  PRIVATE SECTION.

    " Gemeinsame Key-Value-Tabelle des Teams
    DATA mt_config TYPE STANDARD TABLE OF zcs01_key_value
      WITH EMPTY KEY.

    " Standardwert für die E-Mail-Validierung
    CONSTANTS gc_email_regex TYPE string VALUE
      `^[A-Za-z0-9._%+-]+@[A-Za-z0-9.-]+\.[A-Za-z]{2,}$`.

ENDCLASS.

**********************************************************************

CLASS zcl_cs1_service IMPLEMENTATION.

  METHOD factory.

    " Neue Service-Instanz erzeugen
    ro_service = NEW #( ).

    " Für Unit-Tests ausschließlich Standardwerte verwenden
    IF iv_use_default = abap_false.

      SELECT *
        FROM zcs01_key_value
        INTO TABLE @ro_service->mt_config.

    ENDIF.

  ENDMETHOD.

**********************************************************************


  METHOD get_value.

    DATA(lv_key) = iv_key.

    " Bisherige Schlüsselnamen weiterhin unterstützen
    CASE lv_key.
      WHEN 'EMAIL_REGEX' OR 'EMAIL_CHECK'.
        lv_key = 'EMAIL-CHECK'.

      WHEN 'DEFAULT_COUNTRY'.
        lv_key = 'DEFAULT-COUNTRY'.

      WHEN 'DEFAULT_LANGUAGE'.
        lv_key = 'DEFAULT-LANGUAGE'.

      WHEN 'DEFAULT_CURRENCY'.
        lv_key = 'DEFAULT-CURRENCY'.

      WHEN 'BUSINESS_JEAR' OR 'BUSINESS_YEAR' OR 'BUSINESS-JEAR'.
        lv_key = 'BUSINESS-YEAR'.

      WHEN 'ID_RANGE'.
        lv_key = 'ID-RANGE'.

      WHEN 'TARGET_CURRENCY'.
        lv_key = 'TARGET-CURRENCY'.
    ENDCASE.

    " Standardwerte bei fehlender oder inaktiver Konfiguration
    CASE lv_key.
      WHEN 'EMAIL-CHECK'.
        rv_value = gc_email_regex.

      WHEN 'DEFAULT-COUNTRY'.
        rv_value = 'DE'.

      WHEN 'DEFAULT-LANGUAGE'.
        rv_value = 'D'.

      WHEN 'DEFAULT-CURRENCY'.
        rv_value = 'EUR'.
    ENDCASE.

    " Vorhandene Konfiguration suchen
    READ TABLE mt_config INTO DATA(ls_config)
      WITH KEY datakey = lv_key.

    " Aktiven Tabellenwert verwenden, sonst Standardwert
    IF sy-subrc = 0
      AND ls_config-active = abap_true
      AND ls_config-value IS NOT INITIAL.

      rv_value = ls_config-value.

    ENDIF.

  ENDMETHOD.


**********************************************************************

  METHOD check_email.

    DATA(lv_email) = condense( CONV string( iv_email ) ).

    " Leere E-Mail-Adresse ist bei der Kundenpflege zulässig
    IF lv_email IS INITIAL.
      rv_valid = abap_true.
      RETURN.
    ENDIF.

    " E-Mail-Adresse anhand der Konfiguration prüfen
    rv_valid = xsdbool(
      matches(
        val  = lv_email
        pcre = get_value( 'EMAIL-CHECK' )
      )
    ).

  ENDMETHOD.

ENDCLASS.

