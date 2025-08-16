CLASS zcl_purchase_reg_new DEFINITION
  PUBLIC
  FINAL
  CREATE PUBLIC .

  PUBLIC SECTION.
    INTERFACES if_apj_dt_exec_object .
    INTERFACES if_apj_rt_exec_object .
    INTERFACES if_rap_query_provider.
    INTERFACES if_oo_adt_classrun .

    TYPES: BEGIN OF ty_response,
             ratecgst TYPE f,
             ratesgst TYPE f,
             rateigst TYPE f,
           END OF ty_response.

    CLASS-METHODS: runjob
      IMPORTING parammiro TYPE c.

    CLASS-METHODS: get_tax_rates
      IMPORTING iv_taxcode       TYPE string
      RETURNING VALUE(rs_result) TYPE ty_response.

  PROTECTED SECTION.
  PRIVATE SECTION.
ENDCLASS.



CLASS ZCL_PURCHASE_REG_NEW IMPLEMENTATION.


  METHOD get_tax_rates.
    CLEAR rs_result.

    CASE iv_taxcode.
        " CGST + SGST
      WHEN 'I0' OR 'N0' OR 'R0' OR 'O0'.
        rs_result-ratecgst = 0.
        rs_result-ratesgst = 0.
      WHEN 'I1' OR 'N1' OR 'R1' OR 'O1'.
        rs_result-ratecgst = '2.5' .
        rs_result-ratesgst = '2.5' .
      WHEN 'I2' OR 'N2' OR 'R2' OR 'O2'.
        rs_result-ratecgst = 6.
        rs_result-ratesgst = 6.
      WHEN 'I3' OR 'N3' OR 'R3' OR 'O3'.
        rs_result-ratecgst = 9.
        rs_result-ratesgst = 9.
      WHEN 'I4' OR 'N4' OR 'R4' OR 'O4'.
        rs_result-ratecgst = 14.
        rs_result-ratesgst = 14.

        " IGST
      WHEN 'I5' OR 'N5' OR 'R5' OR 'O5' OR 'MA'.
        rs_result-rateigst = 5.
      WHEN 'I6' OR 'N6' OR 'R6' OR 'O6' OR 'MB'.
        rs_result-rateigst = 12.
      WHEN 'I7' OR 'N7' OR 'R7' OR 'O7' OR 'MC'.
        rs_result-rateigst = 18.
      WHEN 'I8' OR 'N8' OR 'R8' OR 'O8' OR 'MD'.
        rs_result-rateigst = 28.
      WHEN 'I9' OR 'N9' OR 'R9' OR 'O9'.
        rs_result-rateigst = 0.
    ENDCASE.
  ENDMETHOD.


  METHOD if_apj_dt_exec_object~get_parameters.

    et_parameter_def = VALUE #(
      ( selname = 'P_DESCR' kind = if_apj_dt_exec_object=>parameter     datatype = 'C' length = 80 param_text = 'Generate Supplier Invoice No. Parameter'   lowercase_ind = abap_true changeable_ind = abap_true )
    ).

    " Return the default parameters values here
    et_parameter_val = VALUE #(
      ( selname = 'P_DESCR' kind = if_apj_dt_exec_object=>parameter     sign = 'I' option = 'EQ' low = 'Generate Supplier Invoice No. Parameter' )
    ).

  ENDMETHOD.


  METHOD if_apj_rt_exec_object~execute.

    DATA p_descr TYPE c LENGTH 80.

    " Getting the actual parameter values
    LOOP AT it_parameters INTO DATA(ls_parameter).
      CASE ls_parameter-selname.
        WHEN 'P_DESCR'. p_descr = ls_parameter-low.
      ENDCASE.
    ENDLOOP.

    runjob( p_descr ).
  ENDMETHOD.


  METHOD if_oo_adt_classrun~main.

    runjob( '' ).

  ENDMETHOD.


  METHOD if_rap_query_provider~select.

    IF io_request->is_data_requested( ).
    ENDIF.
  ENDMETHOD.


  METHOD runjob.

    DATA: ls_response TYPE zdt_pur_reg_new.
    DATA: ls_intgresponse TYPE zintegration_tab.

    DATA localparamno TYPE c LENGTH 20.
    DATA amountsign TYPE int2.

    DATA maxpostingdate TYPE d.
    DATA deleteString TYPE c LENGTH 4.
    DATA: lv_tstamp TYPE timestamp, lv_date TYPE d, lv_time TYPE t, lv_dst TYPE abap_bool.

    GET TIME STAMP FIELD lv_tstamp.
    CONVERT TIME STAMP lv_tstamp TIME ZONE sy-zonlo INTO DATE lv_date TIME lv_time DAYLIGHT SAVING TIME lv_dst.

    deleteString = |{ lv_date+6(2) }| && |{ lv_time+0(2) }|.

    SELECT SINGLE intgpath FROM zintegration_tab
    WHERE intgmodule = 'PURCHASEREGISTER'
    INTO @localparamno.
    IF localparamno IS INITIAL.
      localparamno = parammiro.
    ELSE.
      ls_intgresponse-intgmodule = 'PURCHASEREGISTER'.
      ls_intgresponse-intgpath = ''.
      MODIFY zintegration_tab FROM @ls_intgresponse.
      COMMIT WORK.
    ENDIF.

    IF deleteString = localparamno+7(4).
      DELETE FROM zdt_pur_reg_new WHERE supplierinvoice IS NOT INITIAL.
      COMMIT WORK.
      localparamno = ''.
      RETURN.
    ENDIF.

    SELECT FROM zdt_pur_reg_new
      FIELDS MAX( postingdate )
      WHERE supplierinvoice IS NOT INITIAL
      INTO @maxpostingdate .
    IF maxpostingdate IS INITIAL.
      maxpostingdate = 20010101.
    ELSE.
      maxpostingdate = maxpostingdate - 30.
    ENDIF.

    IF localparamno = ''.

      SELECT  FROM I_SupplierInvoiceAPI01 AS c
      LEFT JOIN I_SuplrInvcItemPurOrdRefAPI01  AS a ON a~SupplierInvoice = c~SupplierInvoice AND a~FiscalYear = c~FiscalYear
      AND a~SuplrInvcDeliveryCostCndnType IS INITIAL
      LEFT JOIN I_PurchaseOrderItemAPI01 AS li ON a~PurchaseOrder = li~PurchaseOrder AND li~PurchaseOrderItem = a~PurchaseOrderItem
      LEFT JOIN zmaterial_table AS li4 ON li~Material = li4~mat
      LEFT JOIN i_purchaseorderapi01 AS li6 ON li~PurchaseOrder = li6~PurchaseOrder
      LEFT JOIN I_BusinessPartner AS li7 ON li6~Supplier = li7~BusinessPartner
      LEFT JOIN I_BusinessPartnerLegalFormText AS li8 ON li7~LegalForm = li8~LegalForm AND li8~Language = 'E'
      LEFT JOIN i_purchaseorderitemtp_2 AS li9 ON li~PurchaseOrder = li9~PurchaseOrder AND li~PurchaseOrderItem = li9~PurchaseOrderItem
      LEFT JOIN I_SupplierQuotation_Api01 AS li11 ON li9~SupplierQuotation = li11~SupplierQuotation
      LEFT JOIN i_purchaserequisitionitemapi01 AS li13 ON li13~PurchaseRequisition = li~PurchaseRequisition AND li13~PurchaseRequisitionitem = li~PurchaseOrderItem
      LEFT JOIN I_Producttext AS p  ON p~product = a~PurchaseOrderItemMaterial AND p~language = 'E'
      LEFT JOIN c_supplierinvoicedex AS q ON q~supplierinvoice = a~supplierinvoice AND q~fiscalyear = a~fiscalyear
      LEFT JOIN i_supplier AS r ON r~supplier = q~invoicingparty
      LEFT JOIN i_product AS s ON s~product = a~PurchaseOrderItemMaterial
      LEFT JOIN ztable_plant AS t ON t~plant_code = a~plant AND t~comp_code = c~companycode
      FIELDS  c~CompanyCode , c~FiscalYear, c~SupplierInvoice, c~SupplierInvoiceWthnFiscalYear, c~PostingDate , c~invoicegrossamount,
              a~PurchaseOrderItem, a~SupplierInvoiceItem ,
              a~PurchaseOrder, a~SupplierInvoiceItemAmount, a~taxcode, a~debitcreditcode,
              a~FreightSupplier , a~TaxJurisdiction AS SInvwithFYear, a~plant,
              a~PurchaseOrderItemMaterial AS material, a~QuantityInPurchaseOrderUnit, a~QtyInPurchaseOrderPriceUnit,
              a~PurchaseOrderQuantityUnit, a~PurchaseOrderPriceUnit, a~ReferenceDocument , a~ReferenceDocumentitem , a~ReferenceDocumentFiscalYear , c~documentdate ,
              r~BusinessPartnerPanNumber , r~SupplierName , r~BPPanReferenceNumber , r~taxnumber3, r~SupplierCorporateGroup,
              li~BaseUnit, li~profitcenter, li~Plant AS plantcity, li~Plant AS plantpin , li4~trade_name ,
              li8~LegalFormDescription, li9~SupplierQuotation, li11~SupplierQuotation AS sq,
              li11~QuotationSubmissionDate , li6~PurchaseOrderType, li6~PurchasingOrganization, li6~PurchasingGroup, li6~PaymentTerms , li6~supplier AS frsup ,
              li~OrderQuantity ,li~NetAmount , li13~PurReqCreationDate , li~PurchaseRequisition , li13~RequestedQuantity ,
              li~OverdelivTolrtdLmtRatioInPct , li6~PurchaseOrderType AS po_type , li~UnderdelivTolrtdLmtRatioInPct,  " , li5~DocumentDate  , li5~PostingDate as postingdate2 , li12~DocumentReferenceID
              p~productname, q~SupplierInvoiceIDByInvcgParty, s~productgroup, s~producttype,
              t~city , t~Address1 , t~address2 ,t~address3, t~pin
              WHERE a~PurchaseOrder IS NOT INITIAL
              AND c~PostingDate >= @maxpostingdate
              INTO TABLE @DATA(it_header) PRIVILEGED ACCESS.

    ELSE.
      DELETE FROM zdt_pur_reg_new WHERE supplierinvoice = @localparamno.

      SELECT  FROM I_SupplierInvoiceAPI01 AS c
      LEFT JOIN I_SuplrInvcItemPurOrdRefAPI01  AS a ON a~SupplierInvoice = c~SupplierInvoice AND a~FiscalYear = c~FiscalYear
      AND a~SuplrInvcDeliveryCostCndnType IS INITIAL
      LEFT JOIN I_PurchaseOrderItemAPI01 AS li ON a~PurchaseOrder = li~PurchaseOrder AND li~PurchaseOrderItem = a~PurchaseOrderItem
      LEFT JOIN zmaterial_table AS li4 ON li~Material = li4~mat
      LEFT JOIN i_purchaseorderapi01 AS li6 ON li~PurchaseOrder = li6~PurchaseOrder
      LEFT JOIN I_BusinessPartner AS li7 ON li6~Supplier = li7~BusinessPartner
      LEFT JOIN I_BusinessPartnerLegalFormText AS li8 ON li7~LegalForm = li8~LegalForm AND li8~Language = 'E'
      LEFT JOIN i_purchaseorderitemtp_2 AS li9 ON li~PurchaseOrder = li9~PurchaseOrder AND li~PurchaseOrderItem = li9~PurchaseOrderItem
      LEFT JOIN I_SupplierQuotation_Api01 AS li11 ON li9~SupplierQuotation = li11~SupplierQuotation
      LEFT JOIN i_purchaserequisitionitemapi01 AS li13 ON li13~PurchaseRequisition = li~PurchaseRequisition AND li13~PurchaseRequisitionitem = li~PurchaseOrderItem
      LEFT JOIN I_Producttext AS p  ON p~product = a~PurchaseOrderItemMaterial AND p~language = 'E'
      LEFT JOIN c_supplierinvoicedex AS q ON q~supplierinvoice = a~supplierinvoice AND q~fiscalyear = a~fiscalyear
      LEFT JOIN i_supplier AS r ON r~supplier = q~invoicingparty
      LEFT JOIN i_product AS s ON s~product = a~PurchaseOrderItemMaterial
      LEFT JOIN ztable_plant AS t ON t~plant_code = a~plant AND t~comp_code = c~companycode
      FIELDS  c~CompanyCode , c~FiscalYear, c~SupplierInvoice, c~SupplierInvoiceWthnFiscalYear, c~PostingDate,c~invoicegrossamount,
              a~PurchaseOrderItem, a~SupplierInvoiceItem ,
              a~PurchaseOrder, a~SupplierInvoiceItemAmount, a~taxcode, a~debitcreditcode,
              a~FreightSupplier , a~TaxJurisdiction AS SInvwithFYear, a~plant,
              a~PurchaseOrderItemMaterial AS material, a~QuantityInPurchaseOrderUnit, a~QtyInPurchaseOrderPriceUnit,
              a~PurchaseOrderQuantityUnit, PurchaseOrderPriceUnit, a~ReferenceDocument , a~ReferenceDocumentitem , a~ReferenceDocumentFiscalYear , c~documentdate ,
              r~BusinessPartnerPanNumber , r~SupplierName , r~BPPanReferenceNumber , r~taxnumber3, r~SupplierCorporateGroup,
              li~BaseUnit, li~profitcenter, li~Plant AS plantcity, li~Plant AS plantpin , li4~trade_name ,
              li8~LegalFormDescription, li9~SupplierQuotation, li11~SupplierQuotation AS sq,
              li11~QuotationSubmissionDate , li6~PurchaseOrderType, li6~PurchasingOrganization, li6~PurchasingGroup, li6~PaymentTerms , li6~supplier AS frsup ,
              li~OrderQuantity ,li~NetAmount , li13~PurReqCreationDate , li~PurchaseRequisition , li13~RequestedQuantity ,
              li~OverdelivTolrtdLmtRatioInPct , li6~PurchaseOrderType AS po_type , li~UnderdelivTolrtdLmtRatioInPct,  " , li5~DocumentDate  , li5~PostingDate as postingdate2 , li12~DocumentReferenceID
              p~productname, q~SupplierInvoiceIDByInvcgParty, s~productgroup, s~producttype,
              t~city , t~Address1 , t~address2 ,t~address3, t~pin
              WHERE c~SupplierInvoice = @localparamno
              INTO TABLE @it_header PRIVILEGED ACCESS.
    ENDIF.

    IF it_header IS NOT INITIAL.

      SELECT FROM I_IN_BusinessPlaceTaxDetail AS a
      LEFT JOIN  I_Address_2  AS b ON a~AddressID = b~AddressID
      FIELDS a~companycode , a~businessplace , a~BusinessPlaceDescription, a~IN_GSTIdentificationNumber,
      b~Street, b~PostalCode , b~CityName
      INTO TABLE @DATA(it_plant) PRIVILEGED ACCESS.

      SELECT FROM I_taxcodetext FIELDS taxcode, TaxCodeName
      WHERE Language = 'E' AND TaxCodeName IS NOT INITIAL
      INTO TABLE @DATA(it_taxname) PRIVILEGED ACCESS.

      SELECT  FROM I_SuplrInvcItemPurOrdRefAPI01 AS a
      LEFT JOIN c_supplierinvoicedex AS b ON b~SupplierInvoice = a~SupplierInvoice
      LEFT JOIN I_BuPaIdentification AS c ON c~BusinessPartner = b~InvoicingParty
      FIELDS a~purchaseorder, c~BPIdentificationNumber, c~BPIdentificationType, a~supplierinvoice, a~SupplierInvoiceItem
      WHERE c~BPIdentificationType = 'TAN'
      INTO TABLE @DATA(it_vtn) PRIVILEGED ACCESS.

      SELECT FROM I_SuplrInvcItemPurOrdRefAPI01 AS a
      LEFT JOIN i_supplier AS b ON b~supplier = a~FreightSupplier
      FIELDS a~freightsupplier ,
      a~purchaseorder ,
      b~supplierfullname ,
      a~supplierinvoice ,
      a~SupplierInvoiceItem
      WHERE a~SuplrInvcDeliveryCostCndnType  IN ('ZBKQ' , 'ZBKV'  )
      INTO TABLE @DATA(it_bvc) PRIVILEGED ACCESS.

      SELECT  FROM I_SuplrInvcItemPurOrdRefAPI01 AS a
      FIELDS a~supplierinvoice, a~SupplierInvoiceItem, a~FiscalYear, a~SupplierInvoiceItemAmount,
      a~purchaseorder, a~purchaseorderitem, SuplrInvcDeliveryCostCndnType, a~taxcode, a~QtyInPurchaseOrderPriceUnit
      WHERE SupplierInvoice IS NOT INITIAL
      INTO TABLE @DATA(it_taxitems) PRIVILEGED ACCESS.

      SELECT FROM I_SuplrInvcItemPurOrdRefAPI01 AS a
      LEFT JOIN I_PurchaseOrderItemAPI01 AS b ON a~PurchaseOrder = b~PurchaseOrder AND b~PurchaseOrderItem = a~PurchaseOrderItem
      LEFT JOIN i_purchaseorderapi01 AS c ON c~PurchaseOrder = a~PurchaseOrder
      FIELDS a~supplierinvoice , a~supplierinvoiceitem , b~purchaseorderitemtext
      WHERE c~PurchaseOrderType  IN  ( 'ZSRV' , 'ZCAP' , 'NB' )
      INTO TABLE @DATA(it_product2new) PRIVILEGED ACCESS.

    ENDIF.

    LOOP AT it_header INTO DATA(waheader).

      ls_response-supplierinvoice          = waheader-SupplierInvoice.
      ls_response-companycode              = waheader-CompanyCode.
      ls_response-fiscalyearvalue          = waheader-FiscalYear.
      ls_response-postingdate              = waheader-PostingDate.
      ls_response-supplierinvoiceitem      = waheader-SupplierInvoiceItem.
      ls_response-vendor_invoice_date      = waheader-DocumentDate.
      ls_response-product                  = waheader-material.
      ls_response-purchaseorder            = waheader-PurchaseOrder.
      ls_response-baseunit                 = waheader-BaseUnit.
      ls_response-profitcenter             = waheader-ProfitCenter.
      ls_response-purchasingorganization   = waheader-PurchasingOrganization.
      ls_response-purchasinggroup          = waheader-PurchasingGroup.
      ls_response-productname              = waheader-ProductName.
      ls_response-vendorname               = waheader-SupplierName.
      ls_response-vendorpanno              = waheader-BusinessPartnerPanNumber.
      ls_response-vendor_invoice_no        = waheader-SupplierInvoiceIDByInvcgParty.
      ls_response-vendorgstin              = waheader-TaxNumber3.
      ls_response-vendortype               = waheader-SupplierCorporateGroup.
      ls_response-materialgroup            = waheader-ProductGroup.
      ls_response-materialtype             = waheader-ProductType.
      ls_response-plantcity                = waheader-city.
      ls_response-plantadr                 = |{ waheader-address1 }{ waheader-address2 }{ waheader-address3 }|.
      ls_response-plantpin                 = waheader-pin.
      ls_response-vendorcode               = waheader-frsup.
      ls_response-miroquantity             = waheader-qtyinpurchaseorderpriceunit .

      READ TABLE it_taxname INTO DATA(wa_taxname) WITH KEY TaxCode = waheader-TaxCode.
      IF wa_taxname IS NOT INITIAL.
        ls_response-taxcodename                = wa_taxname-TaxCodeName.
      ENDIF.

      IF ls_response-productname IS INITIAL.
        READ TABLE it_product2new INTO DATA(wa_product2new) WITH KEY supplierinvoice = waheader-supplierinvoice supplierinvoiceitem = waheader-supplierinvoiceitem.
        ls_response-productname = wa_product2new-purchaseorderitemtext.
      ENDIF.

      READ TABLE it_plant INTO DATA(wa_plant) WITH KEY businessplace = waheader-plant companycode = waheader-companycode.
      ls_response-plantname = wa_plant-BusinessPlaceDescription.
      ls_response-plantgst = wa_plant-IN_GSTIdentificationNumber.

      DATA : miqty TYPE p DECIMALS 2.
      miqty = waheader-qtyinpurchaseorderpriceunit.
      ls_response-mirouom = waheader-purchaseorderpriceunit.

      IF waheader-QtyInPurchaseOrderPriceUnit <> 0.
        ls_response-basicrate = waheader-SupplierInvoiceItemAmount / miqty.
      ELSE.
        ls_response-basicrate = 0.
      ENDIF.

      ls_response-rateigst   = 0.
      ls_response-ratecgst   = 0.
      ls_response-ratesgst   = 0.

      DATA lv_taxcodehdr TYPE string.
      lv_taxcodehdr = waheader-TaxCode.
      DATA(wa_taxitemrates) = get_tax_rates( iv_taxcode = lv_taxcodehdr ).
      ls_response-ratecgst = wa_taxitemrates-ratecgst.
      ls_response-ratesgst = wa_taxitemrates-ratesgst.
      ls_response-rateigst = wa_taxitemrates-rateigst.

      SELECT FROM i_operationalacctgdocitem FIELDS TaxItemAcctgDocItemRef, IN_HSNOrSACCode
      WHERE OriginalReferenceDocument = @waheader-SupplierInvoiceWthnFiscalYear AND PurchasingDocument = @waheader-PurchaseOrder
      AND PurchasingDocumentItem = @waheader-PurchaseOrderItem AND CompanyCode = @waheader-CompanyCode
      AND FiscalYear = @waheader-FiscalYear AND AccountingDocumentType = 'RE'
      AND AssignmentReference IS NOT INITIAL AND TaxItemAcctgDocItemRef IS NOT INITIAL
      INTO TABLE @DATA(lvaccdoc) PRIVILEGED ACCESS.

      LOOP AT lvaccdoc INTO DATA(wa_accdoc).
        ls_response-hsncode = wa_accdoc-IN_HSNOrSACCode.

        SELECT SINGLE FROM  i_operationalacctgdocitem
        FIELDS SUM( AmountInCompanyCodeCurrency )
        WHERE OriginalReferenceDocument = @waheader-SupplierInvoiceWthnFiscalYear
        AND TaxItemAcctgDocItemRef = @wa_accdoc-TaxItemAcctgDocItemRef
        AND TransactionTypeDetermination IN ( 'JRI', 'JRM' )
        AND AccountingDocumentItemType = 'T'
        INTO @DATA(lvrevigst).

        SELECT SINGLE FROM  i_operationalacctgdocitem
        FIELDS SUM( AmountInCompanyCodeCurrency )
        WHERE OriginalReferenceDocument = @waheader-SupplierInvoiceWthnFiscalYear
        AND TaxItemAcctgDocItemRef = @wa_accdoc-TaxItemAcctgDocItemRef
        AND TransactionTypeDetermination = 'JRC'
        AND AccountingDocumentItemType = 'T'
        INTO @DATA(lvlocalrevtax).

        ls_response-reversecgst = ls_response-reversecgst + lvlocalrevtax.
        ls_response-reversesgst = ls_response-reversesgst + lvlocalrevtax.
        ls_response-reverseigst = ls_response-reverseigst + lvrevigst.

      ENDLOOP.

      DATA lv_taxcode2 TYPE string.
      lv_taxcode2 = waheader-TaxCode.
      DATA(wa_taxes2) = get_tax_rates( iv_taxcode = lv_taxcode2 ).

      ls_response-cgst = ( waheader-SupplierInvoiceItemAmount * wa_taxes2-ratecgst ) / 100.
      ls_response-sgst = ( waheader-SupplierInvoiceItemAmount * wa_taxes2-ratesgst ) / 100.
      ls_response-igst = ( waheader-SupplierInvoiceItemAmount * wa_taxes2-rateigst ) / 100.

      READ TABLE it_taxitems INTO DATA(wa_taxcoc) WITH KEY supplierinvoice = waheader-supplierinvoice
                                                                              fiscalyear = waheader-fiscalyear
                                                                              purchaseorder = waheader-purchaseorder
                                                                              purchaseorderitem = waheader-purchaseorderitem
                                                                              SuplrInvcDeliveryCostCndnType = 'ZCOC'.

      READ TABLE it_taxitems ASSIGNING FIELD-SYMBOL(<wa_taxfrv>) WITH KEY supplierinvoice = waheader-supplierinvoice
                                                                              fiscalyear = waheader-fiscalyear
                                                                              purchaseorder = waheader-purchaseorder
                                                                              purchaseorderitem = waheader-purchaseorderitem
                                                                              SuplrInvcDeliveryCostCndnType = 'ZFRV'.

      IF <wa_taxfrv>  IS ASSIGNED.
        DATA lv_taxcode TYPE string.
        lv_taxcode = <wa_taxfrv>-TaxCode.
        DATA(wa_taxes) = get_tax_rates( iv_taxcode = lv_taxcode ).
        ls_response-cgst += ( <wa_taxfrv>-SupplierInvoiceItemAmount * wa_taxes-ratecgst ) / 100.
        ls_response-sgst += ( <wa_taxfrv>-SupplierInvoiceItemAmount * wa_taxes-ratesgst ) / 100.
        ls_response-igst += ( <wa_taxfrv>-SupplierInvoiceItemAmount * wa_taxes-rateigst ) / 100.
        ls_response-freightval = <wa_taxfrv>-SupplierInvoiceItemAmount.
        ls_response-freightqty = <wa_taxfrv>-QtyInPurchaseOrderPriceUnit.
        CLEAR: lv_taxcode, wa_taxes.
        UNASSIGN <wa_taxfrv>.
      ENDIF.

      READ TABLE it_taxitems ASSIGNING FIELD-SYMBOL(<wa_taxfrq>) WITH KEY supplierinvoice = waheader-supplierinvoice
                                                                        fiscalyear = waheader-fiscalyear
                                                                        purchaseorder = waheader-purchaseorder
                                                                        purchaseorderitem = waheader-purchaseorderitem
                                                                        SuplrInvcDeliveryCostCndnType = 'ZFRQ'.

      IF <wa_taxfrq>  IS ASSIGNED.
        DATA lv_taxcodeq TYPE string.
        lv_taxcodeq = <wa_taxfrq>-TaxCode.
        DATA(wa_taxesq) = get_tax_rates( iv_taxcode = lv_taxcodeq ).
        ls_response-cgst += ( <wa_taxfrq>-SupplierInvoiceItemAmount * wa_taxesq-ratecgst ) / 100.
        ls_response-sgst += ( <wa_taxfrq>-SupplierInvoiceItemAmount * wa_taxesq-ratesgst ) / 100.
        ls_response-igst += ( <wa_taxfrq>-SupplierInvoiceItemAmount * wa_taxesq-rateigst ) / 100.
        ls_response-freightval = <wa_taxfrq>-SupplierInvoiceItemAmount.
        ls_response-freightqty = <wa_taxfrq>-QtyInPurchaseOrderPriceUnit.
        CLEAR: lv_taxcodeq, wa_taxesq.
        UNASSIGN <wa_taxfrq>.
      ENDIF.

      IF ls_response-cgst < 0 OR ls_response-sgst < 0 OR ls_response-igst < 0.
        ls_response-netamount = waheader-SupplierInvoiceItemAmount * -1.
      ELSE.
        ls_response-netamount = waheader-SupplierInvoiceItemAmount.
      ENDIF.

      ls_response-taxamount                  = ls_response-igst + ls_response-sgst + ls_response-cgst
                                                + ls_response-reverseigst + ls_response-reversesgst + ls_response-reversecgst.
      ls_response-totalamount                = waheader-SupplierInvoiceItemAmount + ls_response-taxamount + ls_response-freightval."+ ls_response-netamount

      IF waheader-debitcreditcode = 'H'.
        ls_response-miroquantity = ( waheader-qtyinpurchaseorderpriceunit ) * -1.
        ls_response-igst *= -1.
        ls_response-cgst *= -1.
        ls_response-sgst *= -1.
        ls_response-reverseigst *= -1.
        ls_response-reversecgst *= -1.
        ls_response-reversesgst *= -1.
        ls_response-taxamount *= -1.
        ls_response-netamount *= -1.
*        ls_response-taxamount *= -1.
        ls_response-freightval *= -1.
        ls_response-totalamount *= -1.
      ENDIF.

      READ TABLE it_vtn INTO DATA(wa_vtn) WITH KEY SupplierInvoice = waheader-SupplierInvoice SupplierInvoiceItem = waheader-SupplierInvoiceItem .
      ls_response-vendortanno = wa_vtn-BPIdentificationNumber.

      DATA : comb3 TYPE string .
      comb3 = |{ waheader-SupplierInvoice }{ waheader-fiscalyear }|.

      SELECT FROM I_SuplrInvcItemPurOrdRefAPI01 AS i
      LEFT JOIN i_supplierinvoiceapi01 AS a ON a~SupplierInvoice = i~SupplierInvoice AND a~FiscalYear = i~FiscalYear
      LEFT JOIN I_OperationalAcctgDocItem AS b ON b~OriginalReferenceDocument = @comb3 AND b~FiscalYear = a~FiscalYear
      LEFT JOIN I_Supplier AS c ON c~Supplier = b~Supplier
      FIELDS b~AccountingDocumentType ,
      i~supplierinvoice , i~fiscalyear, i~supplierinvoiceITEM ,
      b~OriginalReferenceDocument
      INTO TABLE @DATA(it_comb3) PRIVILEGED ACCESS.

      READ TABLE it_comb3 INTO DATA(wa_comb3) WITH KEY supplierinvoice = waheader-SupplierInvoice  supplierinvoiceitem = waheader-SupplierInvoiceItem fiscalyear = waheader-fiscalyear.
      ls_response-mirodocumenttype = wa_comb3-AccountingDocumentType.
      ls_response-originalreferencedocument = wa_comb3-OriginalReferenceDocument.
      CLEAR : wa_comb3, comb3 .

      READ TABLE it_taxitems ASSIGNING  FIELD-SYMBOL(<wa_taxzaid>) WITH KEY SupplierInvoice = waheader-SupplierInvoice
                                                                           FiscalYear = waheader-FiscalYear
                                                                           purchaseorder = waheader-purchaseorder
                                                                           purchaseorderitem = waheader-purchaseorderitem
                                                                           SuplrInvcDeliveryCostCndnType = 'ZAID'.
      IF <wa_taxzaid> IS ASSIGNED.
        ls_response-aidcper = <wa_taxzaid>-SupplierInvoiceItemAmount.
        UNASSIGN <wa_taxzaid>.
      ENDIF.
      READ TABLE it_taxitems ASSIGNING  FIELD-SYMBOL(<wa_taxzbkq>) WITH KEY SupplierInvoice = waheader-SupplierInvoice
                                                                           FiscalYear = waheader-FiscalYear
                                                                           purchaseorder = waheader-purchaseorder
                                                                           purchaseorderitem = waheader-purchaseorderitem
                                                                           SuplrInvcDeliveryCostCndnType = 'ZBKQ'.
      IF <wa_taxzbkq> IS ASSIGNED.
        ls_response-brokerchargesqty = <wa_taxzbkq>-SupplierInvoiceItemAmount.
        UNASSIGN <wa_taxzbkq>.
      ENDIF.
      READ TABLE it_taxitems ASSIGNING  FIELD-SYMBOL(<wa_taxzbkv>) WITH KEY SupplierInvoice = waheader-SupplierInvoice
                                                                           FiscalYear = waheader-FiscalYear
                                                                           purchaseorder = waheader-purchaseorder
                                                                           purchaseorderitem = waheader-purchaseorderitem
                                                                           SuplrInvcDeliveryCostCndnType = 'ZBKV'.
      IF <wa_taxzbkv> IS ASSIGNED.
        ls_response-brokerchargesval = <wa_taxzbkv>-SupplierInvoiceItemAmount.
        UNASSIGN <wa_taxzbkv>.
      ENDIF.

      READ TABLE it_bvc INTO DATA(wa_bvc) WITH KEY SupplierInvoice = waheader-SupplierInvoice SupplierInvoiceItem = waheader-SupplierInvoiceItem.
      ls_response-brokervendorcode = wa_bvc-FreightSupplier.
      ls_response-brokervendorname = wa_bvc-SupplierFullName.


      READ TABLE it_taxitems ASSIGNING FIELD-SYMBOL(<wa_taxzsgp>) WITH KEY SupplierInvoice = waheader-SupplierInvoice
                                                                            FiscalYear = waheader-FiscalYear
                                                                            purchaseorder = waheader-purchaseorder
                                                                            purchaseorderitem = waheader-purchaseorderitem
                                                                            SuplrInvcDeliveryCostCndnType = 'ZSGP'.
      IF <wa_taxzsgp> IS ASSIGNED.
        ls_response-safeguardper = <wa_taxzsgp>-SupplierInvoiceItemAmount.
        UNASSIGN <wa_taxzsgp>.
      ENDIF.
      READ TABLE it_taxitems ASSIGNING FIELD-SYMBOL(<wa_tax_zkkp>) WITH KEY SupplierInvoice = waheader-SupplierInvoice
                                                                            FiscalYear = waheader-FiscalYear
                                                                            purchaseorder = waheader-purchaseorder
                                                                            purchaseorderitem = waheader-purchaseorderitem
                                                                            SuplrInvcDeliveryCostCndnType = 'ZKKP'.
      IF <wa_tax_zkkp> IS ASSIGNED.
        ls_response-kisankalyantax = <wa_tax_zkkp>-SupplierInvoiceItemAmount.
        UNASSIGN <wa_tax_zkkp>.
      ENDIF.
      READ TABLE it_taxitems ASSIGNING FIELD-SYMBOL(<wa_tax_jswc>) WITH KEY SupplierInvoice = waheader-SupplierInvoice
                                                                            FiscalYear = waheader-FiscalYear
                                                                            purchaseorder = waheader-purchaseorder
                                                                            purchaseorderitem = waheader-purchaseorderitem
                                                                            SuplrInvcDeliveryCostCndnType = 'JSWC'.
      IF <wa_tax_jswc> IS ASSIGNED.
        ls_response-cifandcustomduty = <wa_tax_jswc>-SupplierInvoiceItemAmount.
        UNASSIGN <wa_tax_jswc>.
      ENDIF.
      READ TABLE it_taxitems ASSIGNING FIELD-SYMBOL(<wa_tax_zpcv>) WITH KEY SupplierInvoice = waheader-SupplierInvoice
                                                                      FiscalYear = waheader-FiscalYear
                                                                      purchaseorder = waheader-purchaseorder
                                                                      purchaseorderitem = waheader-purchaseorderitem
                                                                      SuplrInvcDeliveryCostCndnType = 'ZPCV'.
      IF <wa_tax_zpcv> IS ASSIGNED.
        ls_response-purchasecomissionval = <wa_tax_zpcv>-SupplierInvoiceItemAmount.
        UNASSIGN <wa_tax_zpcv>.
      ENDIF.
      READ TABLE it_taxitems ASSIGNING FIELD-SYMBOL(<wa_tax_zpcq>) WITH KEY SupplierInvoice = waheader-SupplierInvoice
                                                                      FiscalYear = waheader-FiscalYear
                                                                      purchaseorder = waheader-purchaseorder
                                                                      purchaseorderitem = waheader-purchaseorderitem
                                                                      SuplrInvcDeliveryCostCndnType = 'ZPCQ'.
      IF <wa_tax_zpcq> IS ASSIGNED.
        ls_response-purchasecomissionqty = <wa_tax_zpcq>-SupplierInvoiceItemAmount.
        UNASSIGN <wa_tax_zpcq>.
      ENDIF.
      READ TABLE it_taxitems ASSIGNING FIELD-SYMBOL(<wa_tax_zsvv>) WITH KEY SupplierInvoice = waheader-SupplierInvoice
                                                                      FiscalYear = waheader-FiscalYear
                                                                      purchaseorder = waheader-purchaseorder
                                                                      purchaseorderitem = waheader-purchaseorderitem
                                                                      SuplrInvcDeliveryCostCndnType = 'ZSVV'.
      IF <wa_tax_zsvv> IS ASSIGNED.
        ls_response-surveyorchargesval = <wa_tax_zsvv>-SupplierInvoiceItemAmount.
        UNASSIGN <wa_tax_zsvv>.
      ENDIF.
      READ TABLE it_taxitems ASSIGNING FIELD-SYMBOL(<wa_tax_zsvq>) WITH KEY SupplierInvoice = waheader-SupplierInvoice
                                                                      FiscalYear = waheader-FiscalYear
                                                                      purchaseorder = waheader-purchaseorder
                                                                      purchaseorderitem = waheader-purchaseorderitem
                                                                      SuplrInvcDeliveryCostCndnType = 'ZSVQ'.
      IF <wa_tax_zsvq> IS ASSIGNED.
        ls_response-surveyorchargesqty = <wa_tax_zsvq>-SupplierInvoiceItemAmount.
        UNASSIGN <wa_tax_zsvq>.
      ENDIF.

      READ TABLE it_taxitems ASSIGNING FIELD-SYMBOL(<wa_taxzmnp>) WITH KEY SupplierInvoice = waheader-SupplierInvoice
                                                                      FiscalYear = waheader-FiscalYear
                                                                      purchaseorder = waheader-purchaseorder
                                                                      purchaseorderitem = waheader-purchaseorderitem
                                                                      SuplrInvcDeliveryCostCndnType = 'ZMNP'.
      IF <wa_taxzmnp> IS ASSIGNED.
        ls_response-manditax = <wa_taxzmnp>-SupplierInvoiceItemAmount.
        UNASSIGN <wa_taxzmnp>.
      ENDIF.

      READ TABLE it_taxitems ASSIGNING FIELD-SYMBOL(<wa_taxzchv>) WITH KEY SupplierInvoice = waheader-SupplierInvoice
                                                                      FiscalYear = waheader-FiscalYear
                                                                      purchaseorder = waheader-purchaseorder
                                                                      purchaseorderitem = waheader-purchaseorderitem
                                                                      SuplrInvcDeliveryCostCndnType = 'ZCHV'.
      IF <wa_taxzchv> IS ASSIGNED.
        ls_response-chachargesval = <wa_taxzchv>-SupplierInvoiceItemAmount.
        UNASSIGN <wa_taxzchv>.
      ENDIF.

      READ TABLE it_taxitems ASSIGNING FIELD-SYMBOL(<wa_taxzluq>) WITH KEY SupplierInvoice = waheader-SupplierInvoice
                                                                      FiscalYear = waheader-FiscalYear
                                                                      purchaseorder = waheader-purchaseorder
                                                                      purchaseorderitem = waheader-purchaseorderitem
                                                                      SuplrInvcDeliveryCostCndnType = 'ZLUQ'.
      IF <wa_taxzluq> IS ASSIGNED.
        ls_response-ldguldgchgsqty = <wa_taxzluq>-SupplierInvoiceItemAmount.
        UNASSIGN <wa_taxzluq>.
      ENDIF.

      READ TABLE it_taxitems ASSIGNING FIELD-SYMBOL(<wa_taxzluv>) WITH KEY SupplierInvoice = waheader-SupplierInvoice
                                                                      FiscalYear = waheader-FiscalYear
                                                                      purchaseorder = waheader-purchaseorder
                                                                      purchaseorderitem = waheader-purchaseorderitem
                                                                      SuplrInvcDeliveryCostCndnType = 'ZLUV'.
      IF <wa_taxzluv> IS ASSIGNED.
        ls_response-ldguldgchgsval = <wa_taxzluv>-SupplierInvoiceItemAmount.
        UNASSIGN <wa_taxzluv>.
      ENDIF.

      READ TABLE it_taxitems ASSIGNING FIELD-SYMBOL(<wa_taxzpkp>) WITH KEY SupplierInvoice = waheader-SupplierInvoice
                                                                      FiscalYear = waheader-FiscalYear
                                                                      purchaseorder = waheader-purchaseorder
                                                                      purchaseorderitem = waheader-purchaseorderitem
                                                                      SuplrInvcDeliveryCostCndnType = 'ZPKP'.
      IF <wa_taxzpkp> IS ASSIGNED.
        ls_response-packingchargesper = <wa_taxzpkp>-SupplierInvoiceItemAmount.
        UNASSIGN <wa_taxzpkp>.
      ENDIF.

      READ TABLE it_taxitems ASSIGNING FIELD-SYMBOL(<wa_taxzpkq>) WITH KEY SupplierInvoice = waheader-SupplierInvoice
                                                                      FiscalYear = waheader-FiscalYear
                                                                      purchaseorder = waheader-purchaseorder
                                                                      purchaseorderitem = waheader-purchaseorderitem
                                                                      SuplrInvcDeliveryCostCndnType = 'ZPKQ'.
      IF <wa_taxzpkq> IS ASSIGNED.
        ls_response-packingchargesqty = <wa_taxzpkq>-SupplierInvoiceItemAmount.
        UNASSIGN <wa_taxzpkq>.
      ENDIF.

      READ TABLE it_taxitems ASSIGNING FIELD-SYMBOL(<wa_taxzadp>) WITH KEY SupplierInvoice = waheader-SupplierInvoice
                                                                      FiscalYear = waheader-FiscalYear
                                                                      purchaseorder = waheader-purchaseorder
                                                                      purchaseorderitem = waheader-purchaseorderitem
                                                                      SuplrInvcDeliveryCostCndnType = 'ZADP'.
      IF <wa_taxzadp> IS ASSIGNED.
        ls_response-antidumpingper = <wa_taxzadp>-SupplierInvoiceItemAmount.
        UNASSIGN <wa_taxzadp>.
      ENDIF.

      READ TABLE it_taxitems ASSIGNING FIELD-SYMBOL(<wa_taxzadv>) WITH KEY SupplierInvoice = waheader-SupplierInvoice
                                                                      FiscalYear = waheader-FiscalYear
                                                                      purchaseorder = waheader-purchaseorder
                                                                      purchaseorderitem = waheader-purchaseorderitem
                                                                      SuplrInvcDeliveryCostCndnType = 'ZADV'.
      IF <wa_taxzadv> IS ASSIGNED.
        ls_response-antidumpingvalue = <wa_taxzadv>-SupplierInvoiceItemAmount.
        UNASSIGN <wa_taxzadv>.
      ENDIF.

      READ TABLE it_taxitems ASSIGNING FIELD-SYMBOL(<wa_taxzinp>) WITH KEY SupplierInvoice = waheader-SupplierInvoice
                                                                      FiscalYear = waheader-FiscalYear
                                                                      purchaseorder = waheader-purchaseorder
                                                                      purchaseorderitem = waheader-purchaseorderitem
                                                                      SuplrInvcDeliveryCostCndnType = 'ZINP'.
      IF <wa_taxzinp> IS ASSIGNED.
        ls_response-insurancechargesper = <wa_taxzinp>-SupplierInvoiceItemAmount.
        UNASSIGN <wa_taxzinp>.
      ENDIF.

      READ TABLE it_taxitems ASSIGNING FIELD-SYMBOL(<wa_taxzinv>) WITH KEY SupplierInvoice = waheader-SupplierInvoice
                                                                      FiscalYear = waheader-FiscalYear
                                                                      purchaseorder = waheader-purchaseorder
                                                                      purchaseorderitem = waheader-purchaseorderitem
                                                                      SuplrInvcDeliveryCostCndnType = 'ZINV'.
      IF <wa_taxzinv> IS ASSIGNED.
        ls_response-insurancecost = <wa_taxzinv>-SupplierInvoiceItemAmount.
        UNASSIGN <wa_taxzinv>.
      ENDIF.

      MODIFY zdt_pur_reg_new FROM @ls_response.
      CLEAR: waheader ,ls_response, wa_plant, wa_vtn, wa_bvc, wa_taxitemrates,
              lv_taxcodehdr, wa_product2new , miqty, wa_taxcoc, lv_taxcode2, wa_taxes2.
    ENDLOOP.

  ENDMETHOD.
ENDCLASS.
