*"* use this source file for your ABAP unit test classes


CLASS ltc_email_validation DEFINITION
  FINAL
  FOR TESTING
  DURATION SHORT
  RISK LEVEL HARMLESS.

  PRIVATE SECTION.

    DATA mo_service TYPE REF TO zcl_cs1_service.

    METHODS setup.

    " Positive Testfälle

    METHODS positive_01 FOR TESTING RAISING cx_static_check.
    METHODS positive_02 FOR TESTING RAISING cx_static_check.
    METHODS positive_03 FOR TESTING RAISING cx_static_check.

    " Negative Testfälle

    METHODS negative_01 FOR TESTING RAISING cx_static_check.
    METHODS negative_02 FOR TESTING RAISING cx_static_check.
    METHODS negative_03 FOR TESTING RAISING cx_static_check.

ENDCLASS.

**********************************************************************

CLASS ltc_email_validation IMPLEMENTATION.

  METHOD setup.

    " Standardkonfiguration für unabhängige Unit-Tests verwenden

    mo_service = zcl_cs1_service=>factory(
      iv_use_default = abap_true ).

  ENDMETHOD.

**********************************************************************

  METHOD positive_01.

    " Gültige Standard-E-Mail-Adresse

    cl_abap_unit_assert=>assert_true(
      act = mo_service->check_email( 'info@firma.de' )
      msg = 'Gültige E-Mail-Adresse wurde abgelehnt'(001) ).

  ENDMETHOD.

**********************************************************************

  METHOD positive_02.

    " Gültige E-Mail-Adresse mit Subdomain

    cl_abap_unit_assert=>assert_true(
      act = mo_service->check_email( 'max@shop.firma.de' )
      msg = 'E-Mail mit Subdomain wurde abgelehnt'(002) ).

  ENDMETHOD.

**********************************************************************

  METHOD positive_03.

    " Gültige E-Mail-Adresse mit Pluszeichen

    cl_abap_unit_assert=>assert_true(
      act = mo_service->check_email( 'max+test@firma.com' )
      msg = 'E-Mail mit Pluszeichen wurde abgelehnt'(003) ).

  ENDMETHOD.

**********************************************************************

  METHOD negative_01.

    " Ungültige E-Mail ohne @-Zeichen

    cl_abap_unit_assert=>assert_false(
      act = mo_service->check_email( 'infofirma.de' )
      msg = 'E-Mail ohne @ wurde akzeptiert'(004) ).

  ENDMETHOD.

**********************************************************************

  METHOD negative_02.

    " Ungültige E-Mail ohne Domainendung

    cl_abap_unit_assert=>assert_false(
      act = mo_service->check_email( 'info@firma' )
      msg = 'E-Mail ohne Domainendung wurde akzeptiert'(005) ).

  ENDMETHOD.

**********************************************************************

  METHOD negative_03.

    " Ungültige E-Mail mit Leerzeichen

    cl_abap_unit_assert=>assert_false(
      act = mo_service->check_email( 'in fo@firma.de' )
      msg = 'E-Mail mit Leerzeichen wurde akzeptiert'(006) ).

  ENDMETHOD.

ENDCLASS.


