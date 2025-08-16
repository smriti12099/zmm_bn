CLASS zgateentry_test2 DEFINITION
  PUBLIC
  FINAL
  CREATE PUBLIC.

  PUBLIC SECTION.
    INTERFACES if_oo_adt_classrun.
  PROTECTED SECTION.
  PRIVATE SECTION.
ENDCLASS.



CLASS ZGATEENTRY_TEST2 IMPLEMENTATION.


  METHOD if_oo_adt_classrun~main.

    SELECT FROM zgateentryheader AS a
      LEFT JOIN zgateentrylines AS b ON b~gateentryno = a~gateentryno
      FIELDS b~documentno, b~gateentryno
      INTO TABLE @DATA(lt_gateentry_new).

    LOOP AT lt_gateentry_new INTO DATA(ls_gateentry_new).

      DATA(addzero) = |{ ls_gateentry_new-documentno ALPHA = IN }|.

      SELECT SINGLE FROM i_deliverydocumentitem AS c
        FIELDS c~deliverydocument, c~referencesddocument
        WHERE c~deliverydocument = @addzero
        INTO @DATA(wa_sto).

      SELECT SINGLE FROM i_billingdocumentitem AS d
        FIELDS d~billingdocument, d~referencesddocument
        WHERE d~referencesddocument = @addzero
        INTO @DATA(wa_inv).

      SELECT SINGLE * FROM zgateentryheader
        WHERE gateentryno = @ls_gateentry_new-gateentryno
         INTO @DATA(wa_gateentryheader).

      IF sy-subrc = 0.

        wa_gateentryheader-sto_num     = wa_sto-referencesddocument.
        wa_gateentryheader-invoiceno   = wa_inv-billingdocument.

        MODIFY zgateentryheader FROM @wa_gateentryheader.

      ENDIF.

      CLEAR: wa_inv, wa_sto, addzero, wa_gateentryheader, ls_gateentry_new.

    ENDLOOP.

  ENDMETHOD.
ENDCLASS.
