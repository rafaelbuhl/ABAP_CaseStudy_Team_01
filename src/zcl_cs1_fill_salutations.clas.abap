CLASS zcl_cs1_fill_salutations DEFINITION
  PUBLIC
  FINAL
  CREATE PUBLIC .

  PUBLIC SECTION.

    INTERFACES if_oo_adt_classrun .
  PROTECTED SECTION.
  PRIVATE SECTION.
ENDCLASS.



CLASS zcl_cs1_fill_salutations IMPLEMENTATION.


  METHOD if_oo_adt_classrun~main.

    DATA lt_salutations TYPE STANDARD TABLE OF zcs01_salutation WITH EMPTY KEY.

    lt_salutations = VALUE #(

    ( salutation = 'Herr'     description = 'Herr'(001)      )
    ( salutation = 'Frau'     description = 'Frau'(002)      )
    ( salutation = 'Divers'   description = 'Divers'(003)    )
    ( salutation = 'Firma'    description = 'Firma'(004)     )
    ( salutation = 'Familie'  description = 'Familie'(005)   )
    ( salutation = 'Eheleute' description = 'Eheleute'(006)  )
    ( salutation = 'Dr.'     description = 'Doktor'(007)    )
    ( salutation = 'Prof.'   description = 'Professor'(008) )

  ).

    MODIFY zcs01_salutation FROM TABLE @lt_salutations.
    out->write( |{ lines( lt_salutations ) } Anreden in ZCS01_SALUTATIONS gepflegt.| ).

  ENDMETHOD.
ENDCLASS.
