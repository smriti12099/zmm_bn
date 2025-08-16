CLASS zcl_customertrial DEFINITION
  PUBLIC
  FINAL
  CREATE PUBLIC .

  PUBLIC SECTION.
    INTERFACES if_rap_query_provider.

  PROTECTED SECTION.
  PRIVATE SECTION.
ENDCLASS.



CLASS ZCL_CUSTOMERTRIAL IMPLEMENTATION.


  METHOD if_rap_query_provider~select.
    IF io_request->is_data_requested( ).
      TYPES BEGIN OF ty_value1.
      TYPES: quantity TYPE i_stockquantitycurrentvalue_2-matlwrhsstkqtyinmatlbaseunit,
             value    TYPE i_stockquantitycurrentvalue_2-stockvalueindisplaycurrency.
      TYPES END OF ty_value1.



      TYPES:BEGIN OF ty_value,
              customer                    TYPE  I_OperationalAcctgDocItem-Customer,
              companycode                 TYPE I_OperationalAcctgDocItem-CompanyCode,
              FiscalYear                  TYPE I_OperationalAcctgDocItem-FiscalYear,
              AccountingDocument          TYPE I_OperationalAcctgDocItem-AccountingDocument,
              AccountingDocumentITEM      TYPE I_OperationalAcctgDocItem-AccountingDocumentItem,
              AmountInCompanyCodeCurrency TYPE I_OperationalAcctgDocItem-AmountInCompanyCodeCurrency,
            END OF ty_value.

      DATA wa_bal TYPE ty_value.
      DATA it_bal TYPE TABLE OF ty_value.
      DATA it_bal2 TYPE TABLE OF ty_value.
      DATA it_bal3 TYPE TABLE OF ty_value.
      DATA it_bal4 TYPE TABLE OF ty_value.

      DATA: lt_response    TYPE TABLE OF ZCustomerTrial,
            ls_response    LIKE LINE OF lt_response,
            lt_responseout LIKE lt_response,
            ls_responseout LIKE LINE OF lt_responseout,
            lt_value       TYPE TABLE OF ty_value,
            ls_value       TYPE ty_value,
            lv_price       TYPE p DECIMALS 2,
            openingvalue   TYPE p DECIMALS 2,
            closingvalue   TYPE p DECIMALS 2,
            calcvalue      TYPE p DECIMALS 2.

      DATA(lv_top)           = io_request->get_paging( )->get_page_size( ).
      DATA(lv_skip)          = io_request->get_paging( )->get_offset( ).
      DATA(lv_max_rows) = COND #( WHEN lv_top = if_rap_query_paging=>page_size_unlimited THEN 0
                                  ELSE lv_top ).

      TRY.
          DATA(lt_clause)        = io_request->get_filter( )->get_as_ranges( ).
        CATCH cx_rap_query_filter_no_range INTO DATA(lo_error).
          DATA(lv_msg) = lo_error->get_text( ).
      ENDTRY.
      DATA(lt_parameter)     = io_request->get_parameters( ).
      DATA(lt_fields)        = io_request->get_requested_elements( ).
      DATA(lt_sort)          = io_request->get_sort_elements( ).

      TRY.
          DATA(lt_filter_cond) = io_request->get_filter( )->get_as_ranges( ).
        CATCH cx_rap_query_filter_no_range INTO lo_error.
          lv_msg = lo_error->get_text( ).
      ENDTRY.

      LOOP AT lt_parameter ASSIGNING FIELD-SYMBOL(<fs_p>).
        CASE <fs_p>-parameter_name.
          WHEN 'P_FROMDATE'.   DATA(p_fromdate) = <fs_p>-value.
          WHEN 'P_TODATE'.   DATA(p_todate) = <fs_p>-value.
        ENDCASE.
      ENDLOOP.

      LOOP AT lt_filter_cond INTO DATA(ls_filter_cond).
        IF ls_filter_cond-name = 'CUSTOMERCODE'.
          DATA(lt_customercode) = ls_filter_cond-range[].
        ELSEIF  ls_filter_cond-name = 'CUSTOMERACCOUNTGROUP'.
          DATA(lt_customeraccountgroup) = ls_filter_cond-range[].
        ELSEIF  ls_filter_cond-name = 'REGION'.
          DATA(lt_region) = ls_filter_cond-range[].
        ELSEIF  ls_filter_cond-name = 'POSTINGDATERANGE'.
          DATA(lt_postingdaterange) = ls_filter_cond-range[].
        ELSEIF  ls_filter_cond-name = 'DISTRICTNAME'.
          DATA(lt_districtname) = ls_filter_cond-range[].
        ELSEIF  ls_filter_cond-name = 'COMPANYCODE'.
          DATA(lt_bukrs) = ls_filter_cond-range[].
        ENDIF.
      ENDLOOP.

      LOOP AT lt_customercode INTO DATA(ls_code).
        DATA lv_custcode TYPE c LENGTH 10.
        IF ls_code-low IS NOT INITIAL.
          lv_custcode = |{ ls_code-low ALPHA = IN }|.
          ls_code-low = lv_custcode.
          CLEAR lv_custcode.
        ENDIF.
        IF ls_code-high IS NOT INITIAL.
          lv_custcode = |{ ls_code-high ALPHA = IN }|.
          ls_code-high = lv_custcode.
          CLEAR lv_custcode.
        ENDIF.
        MODIFY lt_customercode FROM ls_code.
      ENDLOOP.

*get basic information
      SELECT FROM I_Customer AS a
      INNER JOIN I_CustomerCompany AS b ON a~Customer = b~Customer
      INNER JOIN I_GLAccountText AS c ON c~GLAccount = b~ReconciliationAccount AND c~Language = 'E'
      FIELDS a~Customer, a~CustomerName, a~CustomerAccountGroup, a~Region, a~DistrictName,
      b~CompanyCode, b~ReconciliationAccount,
      c~GLAccountLongName
      WHERE a~Customer IN @lt_customercode
      AND a~CustomerAccountGroup IN @lt_customeraccountgroup
      AND a~Region IN @lt_region
      AND a~DistrictName IN @lt_districtname
      AND b~CompanyCode IN  @lt_bukrs
      INTO TABLE @DATA(lt_customer).

      SORT lt_customer BY CompanyCode Customer.


      DATA(lv_currdate) = cl_abap_context_info=>get_system_date( ).

* Opening Value
      IF lt_customer IS NOT INITIAL.
        SELECT FROM I_OperationalAcctgDocItem
          FIELDS  customer ,  CompanyCode, FiscalYear, AccountingDocument, AccountingDocumentItem, AmountInCompanyCodeCurrency
          FOR ALL ENTRIES IN @lt_customer WHERE
          CompanyCode = @lt_customer-CompanyCode
          AND customer = @lt_customer-Customer
          AND PostingDate < @p_fromdate
          AND FinancialAccountType = 'D'
          AND SpecialGLCode NE 'H'
          AND SpecialGLCode NE 'F'
          AND ClearingJournalEntry IS INITIAL
          AND AccountingDocumentType NOT IN ( 'WL', 'WA', 'WE' )
          INTO TABLE @DATA(lt_balances) PRIVILEGED ACCESS.

* Opening Value Back Date
        IF p_fromdate < lv_currdate.

          SELECT FROM I_OperationalAcctgDocItem AS a
          FIELDS  a~customer ,  a~CompanyCode, a~FiscalYear, a~AccountingDocument, a~AccountingDocumentItem, a~AmountInCompanyCodeCurrency
          FOR ALL ENTRIES IN @lt_customer WHERE
          a~CompanyCode = @lt_customer-CompanyCode
          AND a~customer = @lt_customer-Customer
          AND a~PostingDate < @p_fromdate
          AND a~FinancialAccountType = 'D'
          AND a~SpecialGLCode NE 'H'
          AND a~SpecialGLCode NE 'F'
*          AND ( ClearingJournalEntry IS INITIAL and ClearingDate > p_fromdate and ClearingDate > p_todate )
           AND
          ( ( a~ClearingJournalEntry IS INITIAL AND a~AccountingDocumentType NOT IN ( 'WL', 'WA', 'WE' ) ) OR
          ( a~ClearingJournalEntry IS NOT INITIAL AND a~clearingdate > @p_fromdate AND clearingdate > @p_todate  AND
          a~accountingdocument <> a~clearingjournalentry and  a~AccountingDocumentType NOT IN ( 'WL', 'WA', 'WE' ) )
          )
          INTO TABLE @lt_balances PRIVILEGED ACCESS.

        ENDIF.

        LOOP AT lt_balances INTO wa_bal.
          wa_bal-fiscalyear = ''.
          wa_bal-accountingdocument = ''.
          wa_bal-accountingdocumentitem = ''.
          COLLECT wa_bal INTO it_bal.
        ENDLOOP.
        CLEAR : lt_balances , wa_bal.


" DEBIT BALANCE
        SELECT FROM I_OperationalAcctgDocItem
          FIELDS  customer,  CompanyCode, FiscalYear, AccountingDocument, AccountingDocumentItem, AmountInCompanyCodeCurrency
          FOR ALL ENTRIES IN @lt_customer WHERE
          CompanyCode = @lt_customer-CompanyCode
          AND customer = @lt_customer-Customer
          AND PostingDate >= @p_fromdate AND PostingDate <= @p_todate
          AND AmountInCompanyCodeCurrency > 0
          AND FinancialAccountType = 'D'
          AND SpecialGLCode NE 'H'
          AND SpecialGLCode NE 'F'
          AND ClearingJournalEntry IS INITIAL
          AND AccountingDocumentType NOT IN ( 'WL', 'WA', 'WE' )
          INTO TABLE @DATA(lt_balances2) PRIVILEGED ACCESS.

* Debit Balance Back Date
        IF p_fromdate < lv_currdate.

          SELECT FROM I_OperationalAcctgDocItem AS a
            FIELDS  a~customer, a~CompanyCode, a~FiscalYear, a~AccountingDocument, a~AccountingDocumentItem, a~AmountInCompanyCodeCurrency
            FOR ALL ENTRIES IN @lt_customer WHERE
            a~CompanyCode = @lt_customer-CompanyCode
            AND a~customer = @lt_customer-Customer
            AND a~PostingDate >= @p_fromdate AND PostingDate <= @p_todate
            AND a~AmountInCompanyCodeCurrency > 0
            AND a~FinancialAccountType = 'D'
            AND a~SpecialGLCode NE 'H'
            AND a~SpecialGLCode NE 'F'
          AND
          ( ( a~ClearingJournalEntry IS INITIAL AND a~AccountingDocumentType NOT IN ( 'WL', 'WA', 'WE' ) ) OR
          ( a~ClearingJournalEntry IS NOT INITIAL AND a~clearingdate > @p_fromdate AND clearingdate > @p_todate  AND
          a~accountingdocument <> a~clearingjournalentry and a~AccountingDocumentType NOT IN ( 'WL', 'WA', 'WE' ) )
          )
            INTO TABLE @lt_balances2 PRIVILEGED ACCESS.

        ENDIF.

        LOOP AT lt_balances2 INTO wa_bal.
          wa_bal-fiscalyear = ''.
          wa_bal-accountingdocument = ''.
          wa_bal-accountingdocumentitem = ''.
          COLLECT wa_bal INTO it_bal2.
        ENDLOOP.
        CLEAR : lt_balances2, wa_bal.


"CREDIT BALANCE
      SELECT FROM I_OperationalAcctgDocItem
       FIELDS  customer,  CompanyCode, FiscalYear, AccountingDocument, AccountingDocumentItem, AmountInCompanyCodeCurrency
       FOR ALL ENTRIES IN @lt_customer WHERE
       CompanyCode = @lt_customer-CompanyCode
       AND customer = @lt_customer-Customer
       AND PostingDate >= @p_fromdate AND PostingDate <= @p_todate
       AND AmountInCompanyCodeCurrency < 0
       AND FinancialAccountType = 'D'
       AND SpecialGLCode NE 'H'
       AND SpecialGLCode NE 'F'
       AND ClearingJournalEntry IS INITIAL
       AND AccountingDocumentType NOT IN ( 'WL', 'WA', 'WE' )
       INTO TABLE @DATA(lt_balances3) PRIVILEGED ACCESS.

* Credit Balance Back Date
      IF p_fromdate < lv_currdate.

          SELECT FROM I_OperationalAcctgDocItem AS a
          FIELDS a~customer, a~CompanyCode, a~FiscalYear, a~AccountingDocument, a~AccountingDocumentItem, a~AmountInCompanyCodeCurrency
          FOR ALL ENTRIES IN @lt_customer WHERE
          a~CompanyCode = @lt_customer-CompanyCode
          AND a~customer = @lt_customer-Customer
          AND a~PostingDate >= @p_fromdate AND PostingDate <= @p_todate
          AND a~AmountInCompanyCodeCurrency < 0
          AND a~FinancialAccountType = 'D'
          AND a~SpecialGLCode NE 'H'
          AND a~SpecialGLCode NE 'F'
          AND
          ( ( a~ClearingJournalEntry IS INITIAL AND a~AccountingDocumentType NOT IN ( 'WL', 'WA', 'WE' ) ) OR
          ( a~ClearingJournalEntry IS NOT INITIAL AND a~clearingdate > @p_fromdate AND clearingdate > @p_todate  AND
          a~accountingdocument <> a~clearingjournalentry and a~AccountingDocumentType NOT IN ( 'WL', 'WA', 'WE' ) )
          )
          INTO TABLE @lt_balances3 PRIVILEGED ACCESS.

        ENDIF.

        LOOP AT lt_balances3 INTO wa_bal.
          wa_bal-fiscalyear = ''.
          wa_bal-accountingdocument = ''.
          wa_bal-accountingdocumentitem = ''.
          COLLECT wa_bal INTO it_bal3.
        ENDLOOP.
        CLEAR : lt_balances3, wa_bal.

      ENDIF.


** Main Loop
      LOOP AT lt_customer INTO DATA(ls_CUSTOMER).

        ls_response-companycode = ls_customer-CompanyCode.
        ls_response-customercode = ls_customer-Customer.
        ls_response-customeraccountgroup = ls_customer-CustomerAccountGroup.
        ls_response-region = ls_customer-Region.
*        ls_response-districtname = ls_customer-DistrictName.
        ls_response-customername = ls_customer-CustomerName.
        ls_response-GL_Code = ls_customer-ReconciliationAccount.
        ls_response-GL_Description = ls_customer-GLAccountLongName.

** Opening Balance

        READ TABLE it_bal INTO DATA(wa_opening_bal) WITH KEY companycode = ls_customer-CompanyCode
        customer = ls_customer-Customer.
        IF wa_opening_bal-amountincompanycodecurrency IS NOT INITIAL.
          ls_response-openingbalance = wa_opening_bal-amountincompanycodecurrency.
        ENDIF.

** Debit Balance

        READ TABLE it_bal2 INTO DATA(wa_opening_bal2) WITH KEY companycode = ls_customer-CompanyCode
         customer = ls_customer-Customer.
        IF wa_opening_bal2-amountincompanycodecurrency IS NOT INITIAL.
          ls_response-debitbalance = wa_opening_bal2-amountincompanycodecurrency.
        ENDIF.

** Credit Balance
        READ TABLE it_bal3 INTO DATA(wa_opening_bal3) WITH KEY companycode = ls_customer-CompanyCode
        customer = ls_customer-Customer.
        IF wa_opening_bal3-amountincompanycodecurrency IS NOT INITIAL.
          ls_response-creditbalance = wa_opening_bal3-amountincompanycodecurrency .
        ENDIF.

** Closing Balance

        ls_response-closingbalance = ls_response-openingbalance + ls_response-creditbalance + ls_response-debitbalance.

        APPEND ls_response TO lt_response.
        CLEAR : ls_response, wa_opening_bal3, wa_opening_bal2, wa_opening_bal.",  lv_creditbal, lv_closingbal.

      ENDLOOP.


*paging way to return huge amount of data
      SORT lt_response BY companycode customeraccountgroup region.
      LOOP AT lt_sort INTO DATA(ls_sort).
        CASE ls_sort-element_name.
          WHEN 'COMPANYCODE'.
            SORT lt_response BY companycode ASCENDING.
            IF ls_sort-descending = abap_true.
              SORT lt_response BY companycode DESCENDING.
            ENDIF.
          WHEN 'CUSTOMERCODE'.
            SORT lt_response BY customercode ASCENDING.
            IF ls_sort-descending = abap_true.
              SORT lt_response BY customercode DESCENDING.
            ENDIF.
          WHEN 'CUSTOMERACCOUNTGROUP'.
            SORT lt_response BY customeraccountgroup ASCENDING.
            IF ls_sort-descending = abap_true.
              SORT lt_response BY customeraccountgroup DESCENDING.
            ENDIF.
          WHEN 'REGION'.
            SORT lt_response BY region ASCENDING.
            IF ls_sort-descending = abap_true.
              SORT lt_response BY region DESCENDING.
            ENDIF.
*          WHEN 'DISTRICTNAME'.
*            SORT lt_response BY districtname ASCENDING.
*            IF ls_sort-descending = abap_true.
*              SORT lt_response BY districtname DESCENDING.
*            ENDIF.
          WHEN 'CUSTOMERNAME'.
            SORT lt_response BY customername ASCENDING.
            IF ls_sort-descending = abap_true.
              SORT lt_response BY customername DESCENDING.
            ENDIF.
          WHEN 'OPENINGBALANCE'.
            SORT lt_response BY openingbalance ASCENDING.
            IF ls_sort-descending = abap_true.
              SORT lt_response BY openingbalance DESCENDING.
            ENDIF.
          WHEN 'DEBITBALANCE'.
            SORT lt_response BY debitbalance ASCENDING.
            IF ls_sort-descending = abap_true.
              SORT lt_response BY debitbalance DESCENDING.
            ENDIF.
          WHEN 'CREDITBALANCE'.
            SORT lt_response BY creditbalance ASCENDING.
            IF ls_sort-descending = abap_true.
              SORT lt_response BY creditbalance DESCENDING.
            ENDIF.
          WHEN 'CLOSINGBALANCE'.
            SORT lt_response BY closingbalance ASCENDING.
            IF ls_sort-descending = abap_true.
              SORT lt_response BY closingbalance DESCENDING.
            ENDIF.
          WHEN 'ADJUSTMENTDRCR'.
            SORT lt_response BY AdjustmentDrCr ASCENDING.
            IF ls_sort-descending = abap_true.
              SORT lt_response BY AdjustmentDrCr DESCENDING.
            ENDIF.
          WHEN 'PAYMENTDR'.
            SORT lt_response BY PaymentDr ASCENDING.
            IF ls_sort-descending = abap_true.
              SORT lt_response BY PaymentDr DESCENDING.
            ENDIF.
          WHEN 'PAYMENTCR'.
            SORT lt_response BY PaymentCr ASCENDING.
            IF ls_sort-descending = abap_true.
              SORT lt_response BY PaymentCr DESCENDING.
            ENDIF.
          WHEN 'BILLINGDR'.
            SORT lt_response BY BillingDr ASCENDING.
            IF ls_sort-descending = abap_true.
              SORT lt_response BY BillingDr DESCENDING.
            ENDIF.
          WHEN 'CREDITMEMOCR'.
            SORT lt_response BY CreditMemoCr ASCENDING.
            IF ls_sort-descending = abap_true.
              SORT lt_response BY CreditMemoCr DESCENDING.
            ENDIF.
          WHEN 'DIRECTINVOICEDR'.
            SORT lt_response BY DirectInvoiceDr ASCENDING.
            IF ls_sort-descending = abap_true.
              SORT lt_response BY DirectInvoiceDr DESCENDING.
            ENDIF.
          WHEN 'ADVANCEAMOUNTCR'.
            SORT lt_response BY AdvanceAmountCr ASCENDING.
            IF ls_sort-descending = abap_true.
              SORT lt_response BY AdvanceAmountCr DESCENDING.
            ENDIF.
          WHEN 'GL_CODE'.
            SORT lt_response BY GL_Code ASCENDING.
            IF ls_sort-descending = abap_true.
              SORT lt_response BY GL_Code DESCENDING.
            ENDIF.
          WHEN 'GL_DESCRIPTION'.
            SORT lt_response BY GL_Description ASCENDING.
            IF ls_sort-descending = abap_true.
              SORT lt_response BY GL_Description DESCENDING.
            ENDIF.
        ENDCASE.
      ENDLOOP.

      lv_max_rows = lv_skip + lv_top.
      IF lv_skip > 0.
        lv_skip = lv_skip + 1.
      ENDIF.

      CLEAR lt_responseout.
      LOOP AT lt_response ASSIGNING FIELD-SYMBOL(<lfs_out_line_item>) FROM lv_skip TO lv_max_rows.
        ls_responseout = <lfs_out_line_item>.
        APPEND ls_responseout TO lt_responseout.
      ENDLOOP.

      io_response->set_total_number_of_records( lines( lt_response ) ).
      io_response->set_data( lt_responseout ).
    ENDIF.


  ENDMETHOD.
ENDCLASS.
