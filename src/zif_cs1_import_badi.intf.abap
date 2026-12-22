INTERFACE zif_cs1_import_badi
  PUBLIC.

  INTERFACES if_badi_interface.

  TYPES: tt_log       TYPE STANDARD TABLE OF zcs01_log WITH EMPTY KEY,
         tt_new_cust  TYPE STANDARD TABLE OF zcs01_customers WITH EMPTY KEY,
         BEGIN OF ty_raw_wrong,
           row_number TYPE i,
           company    TYPE string,
           street     TYPE string,
           postcode   TYPE string,
           city       TYPE string,
           medium     TYPE string,
           value1     TYPE string,
           value2     TYPE string,
           reason     TYPE string,
         END OF ty_raw_wrong,
         tt_raw_wrong TYPE STANDARD TABLE OF ty_raw_wrong WITH EMPTY KEY,
         BEGIN OF ty_wrong_raw,
           row_number TYPE i,
           customerid TYPE zcustomeridt1,
           raw_import TYPE string,
           reason     TYPE string,
         END OF ty_wrong_raw,
         tt_wrong_raw TYPE STANDARD TABLE OF ty_wrong_raw WITH EMPTY KEY.

  METHODS import_finished
    IMPORTING
      iv_new       TYPE i
      iv_updated   TYPE i
      iv_error     TYPE i
      it_log       TYPE tt_log OPTIONAL
      it_wrong_raw TYPE tt_wrong_raw OPTIONAL
    CHANGING
      ct_new_addresses   TYPE tt_new_cust OPTIONAL
      ct_wrong_addresses TYPE tt_raw_wrong OPTIONAL
      cv_message         TYPE string.
ENDINTERFACE.
