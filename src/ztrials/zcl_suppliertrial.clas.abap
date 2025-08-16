CLASS zcl_suppliertrial DEFINITION
  PUBLIC
  FINAL
  CREATE PUBLIC .

  PUBLIC SECTION.
    INTERFACES if_rap_query_provider.

  PROTECTED SECTION.
  PRIVATE SECTION.
ENDCLASS.



CLASS ZCL_SUPPLIERTRIAL IMPLEMENTATION.


  METHOD if_rap_query_provider~select.
    IF io_request->is_data_requested( ).

      DATA: lt_response    TYPE TABLE OF ZSupplierTrial,
            ls_response    LIKE LINE OF lt_response,
            lt_responseout LIKE lt_response,
            ls_responseout LIKE LINE OF lt_responseout.

      TYPES:BEGIN OF ty_bal,
              supplier                    TYPE  I_OperationalAcctgDocItem-Supplier,
              companycode                 TYPE I_OperationalAcctgDocItem-CompanyCode,
              FiscalYear                  TYPE I_OperationalAcctgDocItem-FiscalYear,
              AccountingDocument          TYPE I_OperationalAcctgDocItem-AccountingDocument,
              AccountingDocumentITEM      TYPE I_OperationalAcctgDocItem-AccountingDocumentItem,
              AmountInCompanyCodeCurrency TYPE I_OperationalAcctgDocItem-AmountInCompanyCodeCurrency,
            END OF ty_bal.

      DATA wa_bal TYPE ty_bal.
      DATA it_bal TYPE TABLE OF ty_bal.
      DATA it_bal2 TYPE TABLE OF ty_bal.
      DATA it_bal3 TYPE TABLE OF ty_bal.
      DATA it_bal4 TYPE TABLE OF ty_bal.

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
        CATCH cx_rap_query_filter_no_range INTO DATA(lx_no_sel_option).
          lv_msg = lo_error->get_text( ).
      ENDTRY.

*      LOOP AT lt_parameter ASSIGNING FIELD-SYMBOL(<fs_p>).
*        CASE <fs_p>-parameter_name.
*          WHEN 'P_FROMDATE'.   DATA(p_fromdate) = <fs_p>-value.
*          WHEN 'P_TODATE'.   DATA(p_todate) = <fs_p>-value.
*        ENDCASE.
*      ENDLOOP.

      LOOP AT lt_filter_cond INTO DATA(ls_filter_cond).
        IF ls_filter_cond-name = 'VENDORCODE'.
          DATA(lt_vendorcode) = ls_filter_cond-range[].
        ELSEIF  ls_filter_cond-name = 'SUPPLIERACCOUNTGROUP'.
          DATA(lt_supplieraccountgroup) = ls_filter_cond-range[].
        ELSEIF  ls_filter_cond-name = 'REGION'.
          DATA(lt_region) = ls_filter_cond-range[].
        ELSEIF  ls_filter_cond-name = 'COMPANYCODE'.
          DATA(lt_bukrs) = ls_filter_cond-range[].
        ELSEIF  ls_filter_cond-name = 'POSTINGDATERANGE'.
          DATA(lt_postingdaterange) = ls_filter_cond-range[].
        ELSEIF  ls_filter_cond-name = 'DEBITBALANCE'.
          DATA(lt_debitbalance) = ls_filter_cond-range[].
        ELSEIF  ls_filter_cond-name = 'GL_CODE'.
          DATA(lt_glcode) = ls_filter_cond-range[].

        ENDIF.
      ENDLOOP.

*get basic information

      SELECT FROM I_Supplier AS a
      LEFT JOIN I_SupplierCompany AS b ON a~Supplier = b~Supplier
      LEFT JOIN I_GLAccountText AS c ON c~GLAccount = b~ReconciliationAccount AND c~Language = 'E'
      FIELDS a~Supplier, a~SupplierName, a~SupplierAccountGroup, a~Region,
       b~CompanyCode, b~ReconciliationAccount, c~GLAccountLongName
      WHERE a~Supplier IN @lt_vendorcode
      and b~ReconciliationAccount in @lt_glcode
      AND a~SupplierAccountGroup IN @lt_supplieraccountgroup
      AND a~Region IN @lt_region
      AND b~CompanyCode IN  @lt_bukrs AND b~Supplier = a~Supplier
      INTO TABLE @DATA(lt_supplier).

      SORT lt_supplier BY CompanyCode Supplier.

      READ TABLE lt_postingdaterange INTO DATA(wa_postingdaterange) INDEX 1.
      DATA(lv_fromdate) = wa_postingdaterange-low.
      DATA(lv_todate) = wa_postingdaterange-high.

      IF lt_supplier IS NOT INITIAL.
        "Opening Balances
        SELECT FROM I_OperationalAcctgDocItem
        FIELDS  Supplier,  CompanyCode, FiscalYear, AccountingDocument, AccountingDocumentItem, AmountInCompanyCodeCurrency
        FOR ALL ENTRIES IN @lt_supplier WHERE
        CompanyCode = @lt_supplier-CompanyCode
        AND Supplier = @lt_supplier-Supplier
        AND PostingDate < @lv_fromdate
        AND FinancialAccountType = 'K'
        AND SpecialGLCode NE 'H'
        AND SpecialGLCode NE 'F'
        AND AccountingDocumentType NE 'AB'
        INTO TABLE @DATA(lt_balances) PRIVILEGED ACCESS.

        LOOP AT lt_balances INTO wa_bal.
          wa_bal-fiscalyear = ''.
          wa_bal-accountingdocument = ''.
          wa_bal-accountingdocumentitem = ''.
          COLLECT wa_bal INTO it_bal.
        ENDLOOP.
        CLEAR : lt_balances, wa_bal.

        "Debit Balance
        SELECT FROM I_OperationalAcctgDocItem
        FIELDS  Supplier,  CompanyCode, FiscalYear, AccountingDocument, AccountingDocumentItem, AmountInCompanyCodeCurrency
        FOR ALL ENTRIES IN @lt_supplier WHERE
        CompanyCode = @lt_supplier-CompanyCode
        AND Supplier = @lt_supplier-Supplier
        AND PostingDate >= @lv_fromdate AND PostingDate <= @lv_todate
        AND AmountInCompanyCodeCurrency > 0
        AND FinancialAccountType = 'K'
        AND SpecialGLCode NE 'H'
        AND SpecialGLCode NE 'F'
        AND AccountingDocumentType NE 'AB'
        INTO TABLE @DATA(lt_balances2) PRIVILEGED ACCESS.

        LOOP AT lt_balances2 INTO wa_bal.
          wa_bal-fiscalyear = ''.
          wa_bal-accountingdocument = ''.
          wa_bal-accountingdocumentitem = ''.
          COLLECT wa_bal INTO it_bal2.
        ENDLOOP.
        CLEAR : lt_balances2, wa_bal.

        "Credit Balance
        SELECT FROM I_OperationalAcctgDocItem
        FIELDS  Supplier,  CompanyCode, FiscalYear, AccountingDocument, AccountingDocumentItem, AmountInCompanyCodeCurrency
        FOR ALL ENTRIES IN @lt_supplier WHERE
        CompanyCode = @lt_supplier-CompanyCode
        AND Supplier = @lt_supplier-Supplier
        AND PostingDate >= @lv_fromdate AND PostingDate <= @lv_todate
        AND AmountInCompanyCodeCurrency < 0
        AND FinancialAccountType = 'K'
        AND SpecialGLCode NE 'H'
        AND SpecialGLCode NE 'F'
        AND AccountingDocumentType NE 'AB'
        INTO TABLE @DATA(lt_balances3) PRIVILEGED ACCESS.

        LOOP AT lt_balances3 INTO wa_bal.
          wa_bal-fiscalyear = ''.
          wa_bal-accountingdocument = ''.
          wa_bal-accountingdocumentitem = ''.
          COLLECT wa_bal INTO it_bal3.
        ENDLOOP.
        CLEAR : lt_balances3, wa_bal.

      ENDIF.

      LOOP AT lt_supplier INTO DATA(ls_supplier).
        ls_response-companycode = ls_supplier-CompanyCode.
        ls_response-vendorcode = ls_supplier-Supplier.
        ls_response-supplieraccountgroup = ls_supplier-SupplierAccountGroup.
        ls_response-region = ls_supplier-Region.
        ls_response-vendorname = ls_supplier-SupplierName.
        ls_response-GL_Code = ls_supplier-ReconciliationAccount.
        ls_response-GL_Description = ls_supplier-GLAccountLongName.

** Opening Balance

        READ TABLE it_bal INTO DATA(wa_opening_bal) WITH KEY companycode = ls_supplier-CompanyCode
        supplier = ls_supplier-Supplier.
        IF wa_opening_bal-amountincompanycodecurrency IS NOT INITIAL.
          ls_response-openingbalance = wa_opening_bal-amountincompanycodecurrency.
        ENDIF.

***** Debit Balance

        READ TABLE it_bal2 INTO DATA(wa_opening_bal2) WITH KEY companycode = ls_supplier-CompanyCode
        supplier = ls_supplier-Supplier.
        IF wa_opening_bal2-amountincompanycodecurrency IS NOT INITIAL.
          ls_response-debitbalance = wa_opening_bal2-amountincompanycodecurrency.
        ENDIF.

***** Credit Balance
        READ TABLE it_bal3 INTO DATA(wa_opening_bal3) WITH KEY companycode = ls_supplier-CompanyCode
        supplier = ls_supplier-Supplier.
        IF wa_opening_bal3-amountincompanycodecurrency IS NOT INITIAL.
          ls_response-creditbalance = wa_opening_bal3-amountincompanycodecurrency .
        ENDIF.
******* Closing Balance

        ls_response-closingbalance = ls_response-openingbalance + ls_response-creditbalance + ls_response-debitbalance.

        APPEND ls_response TO lt_response.
        CLEAR : ls_response, wa_opening_bal3, wa_opening_bal2, wa_opening_bal.",  lv_creditbal, lv_closingbal.
      ENDLOOP.


      SORT lt_response BY companycode vendorcode. "supplieraccountgroup region
      LOOP AT lt_sort INTO DATA(ls_sort).
        CASE ls_sort-element_name.
          WHEN 'VENDORCODE'.
            SORT lt_response BY vendorcode ASCENDING.
            IF ls_sort-descending = abap_true.
              SORT lt_response BY vendorcode DESCENDING.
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
          WHEN 'VENDORNAME'.
            SORT lt_response BY vendorname ASCENDING.
            IF ls_sort-descending = abap_true.
              SORT lt_response BY vendorname DESCENDING.
            ENDIF.
          WHEN 'REGION'.
            SORT lt_response BY region ASCENDING.
            IF ls_sort-descending = abap_true.
              SORT lt_response BY region DESCENDING.
            ENDIF.
          WHEN 'SUPPLIERACCOUNTGROUP'.
            SORT lt_response BY supplieraccountgroup ASCENDING.
            IF ls_sort-descending = abap_true.
              SORT lt_response BY supplieraccountgroup DESCENDING.
            ENDIF.
          WHEN 'COMPANYCODE'.
            SORT lt_response BY companycode ASCENDING.
            IF ls_sort-descending = abap_true.
              SORT lt_response BY companycode DESCENDING.
            ENDIF.
          WHEN 'GL_DESCRIPTION'.
            SORT lt_response BY GL_Description ASCENDING.
            IF ls_sort-descending = abap_true.
              SORT lt_response BY GL_Description DESCENDING.
            ENDIF.
          WHEN 'CLOSINGBALANCE'.
            SORT lt_response BY closingbalance ASCENDING.
            IF ls_sort-descending = abap_true.
              SORT lt_response BY closingbalance DESCENDING.
            ENDIF.
          WHEN 'GL_CODE'.
            SORT lt_response BY GL_Code ASCENDING.
            IF ls_sort-descending = abap_true.
              SORT lt_response BY GL_Code DESCENDING.
            ENDIF.
          WHEN 'POSTINGDATARANGE'.
            SORT lt_response BY postingdaterange ASCENDING.
            IF ls_sort-descending = abap_true.
              SORT lt_response BY postingdaterange DESCENDING.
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
