CLASS zcl_cs1_statistics_factory DEFINITION
  PUBLIC FINAL CREATE PUBLIC.
  PUBLIC SECTION.
    CLASS-METHODS get_instance
      RETURNING VALUE(ro_statistics) TYPE REF TO zif_statistics01.

    CLASS-METHODS get_instance_checked
      EXPORTING eo_statistics TYPE REF TO zif_statistics01
                ev_reason     TYPE string.
ENDCLASS.

CLASS zcl_cs1_statistics_factory IMPLEMENTATION.

  METHOD get_instance.
    get_instance_checked( IMPORTING eo_statistics = ro_statistics ).
  ENDMETHOD.

  METHOD get_instance_checked.
    CONSTANTS lc_interface TYPE zinterfacet1 VALUE 'ZIF_STATISTICS01'.

    CLEAR: eo_statistics, ev_reason.

    " 1. Aktiven Eintrag lesen
    SELECT SINGLE class_name
      FROM zcs01_statistic
      WHERE data_interface = @lc_interface
        AND active         = 'X'
      INTO @DATA(lv_class).
    IF sy-subrc <> 0.
      ev_reason = |{ 'Kein aktiver Eintrag für Interface'(001) } { lc_interface }|.
      RETURN.
    ENDIF.

    " 2. bis 4. RTTI-Prüfungen
    DATA lo_type  TYPE REF TO cl_abap_typedescr.
    DATA lo_class TYPE REF TO cl_abap_classdescr.

    TRY.
        " 2. Existiert der Name überhaupt?
        cl_abap_typedescr=>describe_by_name(
          EXPORTING p_name      = to_upper( lv_class )
          RECEIVING p_descr_ref = lo_type
          EXCEPTIONS type_not_found = 1 OTHERS = 2 ).
        IF sy-subrc <> 0.
          ev_reason = |{ 'Klasse unbekannt:'(002) } { lv_class }|.
          RETURN.
        ENDIF.

        " 3. Ist es eine Klasse (und kein Interface, Typ usw.)?
        IF lo_type IS NOT INSTANCE OF cl_abap_classdescr.
          ev_reason = |{ 'Keine Klasse:'(003) } { lv_class }|.
          RETURN.
        ENDIF.

        lo_class = CAST cl_abap_classdescr( lo_type ).

      CATCH cx_root.
        ev_reason = |{ 'Klasse nicht freigegeben:'(007) } { lv_class }|.
        RETURN.
    ENDTRY.

    " 4. Implementiert die Klasse das Interface?
    IF NOT line_exists( lo_class->interfaces[ name = lc_interface ] ).
      ev_reason = |{ 'Klasse'(004) } { lv_class } { 'impl. Interface nicht.'(005) }|.
      RETURN.
    ENDIF.

    " 5. Instanziieren
    TRY.
        CREATE OBJECT eo_statistics TYPE (lv_class).
      CATCH cx_sy_create_object_error.
        CLEAR eo_statistics.
        ev_reason = |{ 'Instanziierung fehlgeschlagen:'(006) } { lv_class }|.
    ENDTRY.
  ENDMETHOD.

ENDCLASS.
