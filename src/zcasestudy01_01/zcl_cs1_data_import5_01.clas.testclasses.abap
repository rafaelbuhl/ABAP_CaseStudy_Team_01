CLASS ltcl_import DEFINITION DEFERRED.
CLASS zcl_cs1_data_import5_01 DEFINITION LOCAL FRIENDS ltcl_import.

CLASS ltcl_import DEFINITION FINAL FOR TESTING
  RISK LEVEL HARMLESS DURATION SHORT.

  PRIVATE SECTION.
    CLASS-DATA go_env TYPE REF TO if_osql_test_environment.
    DATA mo_cut TYPE REF TO zcl_cs1_data_import5_01.

    CLASS-METHODS class_setup.
    CLASS-METHODS class_teardown.
    METHODS setup.

    " Hilfsmethode: Zeile mit der Beispieladresse aus T106
    METHODS aut_row
      IMPORTING iv_medium     TYPE string OPTIONAL
                iv_v1         TYPE string OPTIONAL
                iv_v2         TYPE string OPTIONAL
      RETURNING VALUE(rs_row) TYPE zcl_cs1_data_import5_01=>ty_split.

    " E-Mail-Regex (6 Fälle)
    METHODS email_valid_simple     FOR TESTING.
    METHODS email_valid_subdomain  FOR TESTING.
    METHODS email_no_at            FOR TESTING.
    METHODS email_no_domain        FOR TESTING.
    METHODS email_with_space       FOR TESTING.

    " Kundenaufbau
    METHODS t106_example           FOR TESTING.
    METHODS duplicates_merged      FOR TESTING.
    METHODS invalid_email_logged   FOR TESTING.
    METHODS empty_company_logged   FOR TESTING.
    METHODS company_truncated      FOR TESTING.
    METHODS unknown_medium_in_memo FOR TESTING.
ENDCLASS.


CLASS ltcl_import IMPLEMENTATION.

  METHOD class_setup.
    " Key-Value-Tabelle durch Testdaten ersetzen (keine echte DB)
    go_env = cl_osql_test_environment=>create(
               i_dependency_list = VALUE #( ( 'ZCS01_KEY_VALUE' ) ) ).

    DATA lt_kv TYPE STANDARD TABLE OF zcs01_key_value WITH EMPTY KEY.
    lt_kv = VALUE #( ( datakey = 'EMAIL_CHECK'
                       value   = '^[A-Za-z0-9._%+\-]+@[A-Za-z0-9.\-]+\.[A-Za-z]{2,}$'
                       active  = 'X' ) ).
    go_env->insert_test_data( lt_kv ).
  ENDMETHOD.

  METHOD class_teardown.
    go_env->destroy( ).
  ENDMETHOD.

  METHOD setup.
    mo_cut = NEW #( ).
    zcl_cs1_data_import5_01=>gv_default_currency = 'EUR'.
    zcl_cs1_data_import5_01=>gv_currency_target  = 'USD'.
    zcl_cs1_data_import5_01=>gv_default_language = 'D'.
    zcl_cs1_data_import5_01=>gv_default_country  = 'DE'.
  ENDMETHOD.

  METHOD aut_row.
    rs_row = VALUE #( firma   = `Autohaus Lüßenhoff GmbH`
                      strasse = `An der Walddörferbahn 7`
                      plz     = `22159`
                      ort     = `Hamburg`
                      medium  = iv_medium
                      value1  = iv_v1
                      value2  = iv_v2 ).
  ENDMETHOD.

  " ---------- E-Mail-Regex ----------
  METHOD email_valid_simple.
    cl_abap_unit_assert=>assert_true( zcl_cs1_data_import5_01=>is_valid_email( 'info@test.de' ) ).
  ENDMETHOD.

  METHOD email_valid_subdomain.
    cl_abap_unit_assert=>assert_true( zcl_cs1_data_import5_01=>is_valid_email( 'max.muster@mail.firma.com' ) ).
  ENDMETHOD.

  METHOD email_no_at.
    cl_abap_unit_assert=>assert_false( zcl_cs1_data_import5_01=>is_valid_email( 'info.test.de' ) ).
  ENDMETHOD.

  METHOD email_no_domain.
    cl_abap_unit_assert=>assert_false( zcl_cs1_data_import5_01=>is_valid_email( 'info@' ) ).
  ENDMETHOD.

  METHOD email_with_space.
    cl_abap_unit_assert=>assert_false( zcl_cs1_data_import5_01=>is_valid_email( 'in fo@test.de' ) ).
  ENDMETHOD.

  " ---------- Kundenaufbau ----------
  METHOD t106_example.
    " Beispiel aus 05_Fallstudie_T106: Dublette, 3 Telefone, Fax, 2 E-Mails
    DATA(lt_split) = VALUE zcl_cs1_data_import5_01=>tt_split(
      ( aut_row( iv_v1 = `040` iv_v2 = `6451001` ) )
      ( aut_row( iv_v1 = `040` iv_v2 = `6451001` ) )
      ( aut_row( iv_v1 = `040` iv_v2 = `6451002` ) )
      ( aut_row( iv_v1 = `040` iv_v2 = `6451003` ) )
      ( aut_row( iv_medium = `Telefax` iv_v1 = `040` iv_v2 = `6451949` ) )
      ( aut_row( iv_medium = `Email` iv_v1 = `info@autohausklein.de` ) )
      ( aut_row( iv_medium = `Email` iv_v1 = `noreply@autohausklein.de` ) ) ).

    DATA(lt_cust) = mo_cut->build_customers( lt_split ).

    cl_abap_unit_assert=>assert_equals( act = lines( lt_cust ) exp = 1 ).
    DATA(ls_cust) = lt_cust[ 1 ].
    cl_abap_unit_assert=>assert_equals( act = ls_cust-phone exp = '040/6451001' ).
    cl_abap_unit_assert=>assert_equals( act = ls_cust-fax   exp = '040/6451949' ).
    cl_abap_unit_assert=>assert_equals( act = ls_cust-email exp = 'info@autohausklein.de' ).
    cl_abap_unit_assert=>assert_true( xsdbool( contains( val = ls_cust-memo sub = '040/6451002' ) ) ).
    cl_abap_unit_assert=>assert_true( xsdbool( contains( val = ls_cust-memo sub = '040/6451003' ) ) ).
    cl_abap_unit_assert=>assert_true( xsdbool( contains( val = ls_cust-memo sub = 'noreply@autohausklein.de' ) ) ).
  ENDMETHOD.

  METHOD duplicates_merged.
    DATA(lt_split) = VALUE zcl_cs1_data_import5_01=>tt_split(
      ( aut_row( iv_v1 = `040` iv_v2 = `6451001` ) )
      ( aut_row( iv_v1 = `040` iv_v2 = `6451001` ) ) ).

    DATA(lt_cust) = mo_cut->build_customers( lt_split ).

    cl_abap_unit_assert=>assert_equals( act = lines( lt_cust ) exp = 1 ).
    cl_abap_unit_assert=>assert_initial( lt_cust[ 1 ]-memo ).
  ENDMETHOD.

  METHOD invalid_email_logged.
    DATA(lt_split) = VALUE zcl_cs1_data_import5_01=>tt_split(
      ( aut_row( iv_medium = `Email` iv_v1 = `kein-at-zeichen` ) ) ).

    DATA(lt_cust) = mo_cut->build_customers( lt_split ).

    cl_abap_unit_assert=>assert_initial( lt_cust[ 1 ]-email ).
    cl_abap_unit_assert=>assert_true( xsdbool( contains( val = lt_cust[ 1 ]-memo sub = 'kein-at-zeichen' ) ) ).
    cl_abap_unit_assert=>assert_equals( act = lines( mo_cut->mt_log ) exp = 1 ).
    cl_abap_unit_assert=>assert_equals( act = mo_cut->mt_log[ 1 ]-field_name exp = 'EMAIL' ).
  ENDMETHOD.

  METHOD empty_company_logged.
    DATA(ls_row) = aut_row( iv_v1 = `040` iv_v2 = `1` ).
    CLEAR ls_row-firma.

    DATA(lt_cust) = mo_cut->build_customers( VALUE #( ( ls_row ) ) ).

    cl_abap_unit_assert=>assert_initial( lt_cust ).
    cl_abap_unit_assert=>assert_equals( act = lines( mo_cut->mt_validation_errors ) exp = 1 ).
    cl_abap_unit_assert=>assert_equals( act = mo_cut->mt_log[ 1 ]-field_name exp = 'COMPANY' ).
  ENDMETHOD.

  METHOD company_truncated.
    DATA(ls_row) = aut_row( iv_v1 = `040` iv_v2 = `1` ).
    ls_row-firma = repeat( val = `A` occ = 70 ).

    DATA(lt_cust) = mo_cut->build_customers( VALUE #( ( ls_row ) ) ).

    cl_abap_unit_assert=>assert_equals( act = strlen( lt_cust[ 1 ]-company ) exp = 60 ).
    cl_abap_unit_assert=>assert_equals( act = mo_cut->mt_log[ 1 ]-field_name exp = 'COMPANY' ).
  ENDMETHOD.

  METHOD unknown_medium_in_memo.
    DATA(lt_cust) = mo_cut->build_customers( VALUE #(
      ( aut_row( iv_medium = `D1Fu` iv_v1 = `123` ) ) ) ).

    cl_abap_unit_assert=>assert_true( xsdbool( contains( val = lt_cust[ 1 ]-memo sub = 'D1Fu' ) ) ).
  ENDMETHOD.

ENDCLASS.
