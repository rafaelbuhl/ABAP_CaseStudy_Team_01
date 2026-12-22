CLASS zcl_cs1_import_badi_std DEFINITION
  PUBLIC FINAL CREATE PUBLIC.
  PUBLIC SECTION.
    INTERFACES zif_cs1_import_badi.
ENDCLASS.

CLASS zcl_cs1_import_badi_std IMPLEMENTATION.
  METHOD zif_cs1_import_badi~import_finished.

    "cv_message = |{ 'Import erfolgreich'(001) }: { iv_new } { 'neu'(002) }, { iv_updated } { 'aktualisiert'(003) }, { iv_error } { 'fehlerhaft'(004) }|.

    IF it_wrong_raw IS NOT INITIAL.
      cv_message = |{ cv_message }{ cl_abap_char_utilities=>newline }{ cl_abap_char_utilities=>newline }{ 'Fehlerhafte Datensätze:'(005) }|.

      LOOP AT it_wrong_raw INTO DATA(ls_raw).
        cv_message = |{ cv_message }{ cl_abap_char_utilities=>newline }| &&
                     |- { 'Zeile'(006) }: { ls_raw-row_number } | &&
                     |[{ 'Kunde'(007) }: { ls_raw-customerid }] | &&
                     |{ ls_raw-raw_import } -> { ls_raw-reason }|.
      ENDLOOP.
    ENDIF.

  ENDMETHOD.
ENDCLASS.
