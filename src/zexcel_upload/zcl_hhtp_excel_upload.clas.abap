class ZCL_HHTP_EXCEL_UPLOAD definition
  public
  create public .

public section.

  interfaces IF_HTTP_SERVICE_EXTENSION .
    DATA :tb_data       TYPE TABLE OF zexcel_upload_tb,
          lt_json_table TYPE TABLE OF zexcel_upload_tb,
          wa_data       TYPE zexcel_upload_tb.

    METHODS: post_html IMPORTING data TYPE string RETURNING VALUE(message) TYPE string.

    DATA: lv_json TYPE string.
protected section.
private section.
ENDCLASS.



CLASS ZCL_HHTP_EXCEL_UPLOAD IMPLEMENTATION.


  method IF_HTTP_SERVICE_EXTENSION~HANDLE_REQUEST.

      DATA(req_method) = request->get_method( ).

    CASE req_method.
      WHEN CONV string( if_web_http_client=>post ).

        " Handle POST request

        DATA(data) = request->get_text( ).

        response->set_text( post_html( data ) ).

    ENDCASE.

  endmethod.


   METHOD post_html.
    IF data IS NOT INITIAL.

      TRY.

          DATA(count) = 0.
          message =  data.

          /ui2/cl_json=>deserialize(
        EXPORTING
          json = data
        CHANGING
          data = tb_data
      ).

          LOOP AT tb_data INTO DATA(wa).
*            insert INTO zmaterialtext VALUES @wa.
            MODIFY zexcel_upload_tb FROM @wa.
          ENDLOOP.


*           LOOP AT tb_data INTO DATA(wa).
*             MODIFY zmaterialtext FROM @wa.
*           ENDLOOP.

          message = |Data uploading Successfully done. |.


        CATCH cx_static_check INTO DATA(er).

          message = |Something Went Wrong: { er->get_longtext( ) }|.

      ENDTRY.

    ELSE.

      message = |No Data Added|.

    ENDIF.
  ENDMETHOD.
ENDCLASS.
