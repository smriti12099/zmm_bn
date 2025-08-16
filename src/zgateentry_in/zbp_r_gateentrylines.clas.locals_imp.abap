CLASS lhc_gateentrylines DEFINITION INHERITING FROM cl_abap_behavior_handler.

  PRIVATE SECTION.

    METHODS updateLines FOR DETERMINE ON SAVE
      IMPORTING keys FOR GateEntryLines~updateLines.
    METHODS calculateTotals FOR DETERMINE ON MODIFY
      IMPORTING keys FOR GateEntryLines~calculateTotals.
    METHODS stonum_inv FOR DETERMINE ON SAVE
      IMPORTING keys FOR GateEntryLines~stonum_inv.


ENDCLASS.

CLASS lhc_gateentrylines IMPLEMENTATION.

  METHOD updateLines.
    READ ENTITIES OF ZR_GateEntryHeader IN LOCAL MODE
      ENTITY GateEntryLines
      FIELDS ( Vendorcode Remarks )
      WITH CORRESPONDING #( keys )
      RESULT DATA(entrylines).

    LOOP AT entrylines INTO DATA(entryline).
      IF entryline-Vendorcode NE '' AND entryline-Remarks = ''.
        MODIFY ENTITIES OF ZR_GateEntryHeader IN LOCAL MODE
          ENTITY GateEntryLines
          UPDATE
          FIELDS ( Remarks ) WITH VALUE #( ( %tky = entryline-%tky Remarks = entryline-Vendorcode ) ).
      ENDIF.
    ENDLOOP.


  ENDMETHOD.



  METHOD stonum_inv.

    READ ENTITIES OF ZR_GateEntryHeader IN LOCAL MODE
          ENTITY GateEntryLines
          FIELDS ( Documentno GateEntryNo )
          WITH CORRESPONDING #( keys )
          RESULT DATA(lt_gateentry_lines).

    LOOP AT lt_gateentry_lines INTO DATA(ls_line).

      DATA(addzero) = |{ ls_line-Documentno ALPHA = IN }|.

      SELECT SINGLE FROM I_DeliveryDocumentItem AS c
        FIELDS c~DeliveryDocument, c~ReferenceSDDocument
        WHERE c~DeliveryDocument = @addzero
        INTO @DATA(wa_sto).

      SELECT SINGLE FROM I_BillingDocumentItem AS d
        FIELDS d~BillingDocument, d~ReferenceSDDocument
        WHERE d~ReferenceSDDocument = @addzero
        INTO @DATA(wa_inv).

      READ ENTITIES OF ZR_GateEntryHeader IN LOCAL MODE
            ENTITY GateEntryHeader
            FIELDS ( GateEntryNo )
            WITH VALUE #( ( GateEntryNo = ls_line-GateEntryNo ) )
            RESULT DATA(lt_gateentry_header).

      LOOP AT lt_gateentry_header INTO DATA(ls_header).
        MODIFY ENTITIES OF ZR_GateEntryHeader IN LOCAL MODE
              ENTITY GateEntryHeader
              UPDATE
              FIELDS ( Sto_num Invoiceno )
              WITH VALUE #(
                ( %tky       = ls_header-%tky
                  Sto_num    = wa_sto-ReferenceSDDocument
                  Invoiceno  = wa_inv-BillingDocument )
              ).
      ENDLOOP.

    ENDLOOP.

  ENDMETHOD.






  METHOD calculateTotals.
    READ ENTITIES OF ZR_GateEntryHeader IN LOCAL MODE
        ENTITY GateEntryLines
        BY \_GateEntryHeader
        FIELDS ( Gateentryno )
         WITH CORRESPONDING #( keys )
         RESULT DATA(lt_gateentry).

    "update involved instances
    MODIFY ENTITIES OF ZR_GateEntryHeader IN LOCAL MODE
      ENTITY GateEntryHeader
        EXECUTE ReCalcTotals
        FROM VALUE #( FOR <fs_key> IN lt_gateentry ( %tky = <fs_key>-%tky ) ).

  ENDMETHOD.


ENDCLASS.

*"* use this source file for the definition and implementation of
*"* local helper classes, interface definitions and type
*"* declarations
