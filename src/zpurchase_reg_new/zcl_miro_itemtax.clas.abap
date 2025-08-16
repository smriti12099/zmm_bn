CLASS zcl_miro_itemtax DEFINITION
  PUBLIC
  FINAL
  CREATE PUBLIC .

  PUBLIC SECTION.

    INTERFACES if_oo_adt_classrun .
  PROTECTED SECTION.
  PRIVATE SECTION.
ENDCLASS.



CLASS ZCL_MIRO_ITEMTAX IMPLEMENTATION.


  METHOD if_oo_adt_classrun~main.

    TYPES: BEGIN OF ty_it,
             supplierinvoice     TYPE c LENGTH 10,
             fiscalyear          TYPE c LENGTH 4,
             supplierinvoiceitem TYPE n LENGTH 6,
             purchaseorder       TYPE c LENGTH 10,
             purchaseorderitem   TYPE n LENGTH 6,
             plant               TYPE c LENGTH 4,
             original            TYPE c LENGTH 20,
           END OF ty_it.

    DATA it TYPE TABLE OF ty_it.
    DATA wa_final TYPE zdt_itemtax_miro.

    SELECT FROM i_suplrinvcitempurordrefapi01 AS a
            FIELDS a~supplierinvoice, a~fiscalyear , a~SupplierInvoiceItem, a~PurchaseOrder, a~PurchaseOrderItem, a~Plant,
                concat( a~SupplierInvoice, a~FiscalYear ) AS original
*                WHERE a~SupplierInvoice = '5105600338'
                INTO TABLE @it PRIVILEGED ACCESS.

    SELECT FROM i_operationalacctgdocitem AS a
    FIELDS
     a~CompanyCode,
     a~OriginalReferenceDocument,
     a~TaxItemAcctgDocItemRef,
     a~TransactionTypeDetermination,
     a~AccountingDocumentItemType,
     a~AmountInCompanyCodeCurrency

   FOR ALL ENTRIES IN @it
   WHERE a~OriginalReferenceDocument     = @it-original
     AND a~TaxItemAcctgDocItemRef        = @it-SupplierInvoiceItem
     AND a~TransactionTypeDetermination IN ('JII', 'JIC', 'JIS')
     AND a~AccountingDocumentItemType    = 'T'

   INTO TABLE @DATA(lt_tax) PRIVILEGED ACCESS.

    SORT lt_tax BY OriginalReferenceDocument TaxItemAcctgDocItemRef.

    LOOP AT it INTO DATA(wa).
      wa_final-supplierinvoice = wa-supplierinvoice.
      wa_final-supplierinvoiceitem = wa-supplierinvoiceitem.
      wa_final-fiscalyear = wa-fiscalyear.
      wa_final-ebeln = wa-purchaseorder.
      wa_final-ebelp = wa-purchaseorderitem.
      wa_final-werks = wa-plant.

      READ TABLE lt_tax INTO DATA(wa_taxigst) WITH KEY OriginalReferenceDocument = wa-original
      TaxItemAcctgDocItemRef = wa-supplierinvoiceitem.
*      TransactionTypeDetermination = 'JII'.
      IF sy-subrc IS NOT INITIAL.
        wa_final-igstamt = wa_taxigst-AmountInCompanyCodeCurrency.
        wa_final-transactiontypedetermination = wa_taxigst-TransactionTypeDetermination.
        DELETE lt_tax WHERE OriginalReferenceDocument = wa-original AND TransactionTypeDetermination = 'JII' AND TaxItemAcctgDocItemRef = wa_taxigst-TaxItemAcctgDocItemRef.
      ENDIF.


      MODIFY it FROM wa_final.
      CLEAR: wa, wa_final, wa_taxigst.
    ENDLOOP.


  ENDMETHOD.
ENDCLASS.
