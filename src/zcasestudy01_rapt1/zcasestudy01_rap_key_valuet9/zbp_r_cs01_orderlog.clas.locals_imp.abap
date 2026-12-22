CLASS LHC_ZR_CS01_ORDERLOG DEFINITION INHERITING FROM CL_ABAP_BEHAVIOR_HANDLER.
  PRIVATE SECTION.
    METHODS:
      GET_GLOBAL_AUTHORIZATIONS FOR GLOBAL AUTHORIZATION
        IMPORTING
           REQUEST requested_authorizations FOR orderlog
        RESULT result,
      validateStatus FOR VALIDATE ON SAVE
            keys FOR orderlog~validateStatus.
ENDCLASS.

CLASS LHC_ZR_CS01_ORDERLOG IMPLEMENTATION.
  METHOD GET_GLOBAL_AUTHORIZATIONS.
  ENDMETHOD.
  METHOD validateStatus.
  READ ENTITIES OF zr_cs01_orderlog IN LOCAL MODE
    ENTITY orderlog
    FIELDS ( OldStatus NewStatus )
    WITH CORRESPONDING #( keys )
    RESULT DATA(logs).

  DATA(valid) = VALUE string_table( ( `BN` ) ( `BO` ) ( `BB` ) ( `BA` ) ( `ST` ) ).

  LOOP AT logs INTO DATA(log).

    " Neuer Status: Pflicht und nur erlaubte Werte
    IF NOT line_exists( valid[ table_line = log-NewStatus ] ).
      APPEND VALUE #( %tky = log-%tky ) TO failed-orderlog.
      APPEND VALUE #( %tky = log-%tky
                      %element-NewStatus = if_abap_behv=>mk-on
                      %msg = new_message_with_text(
                               severity = if_abap_behv_message=>severity-error
                               text     = 'Ungültiger Status (erlaubt: BN, BO, BB, BA, ST)' )
                    ) TO reported-orderlog.
    ENDIF.

    " Alter Status: darf leer sein, sonst nur erlaubte Werte
    IF log-OldStatus IS NOT INITIAL AND NOT line_exists( valid[ table_line = log-OldStatus ] ).
      APPEND VALUE #( %tky = log-%tky ) TO failed-orderlog.
      APPEND VALUE #( %tky = log-%tky
                      %element-OldStatus = if_abap_behv=>mk-on
                      %msg = new_message_with_text(
                               severity = if_abap_behv_message=>severity-error
                               text     = 'Ungültiger Status (erlaubt: BN, BO, BB, BA, ST)' )
                    ) TO reported-orderlog.
    ENDIF.

  ENDLOOP.
ENDMETHOD.

ENDCLASS.
