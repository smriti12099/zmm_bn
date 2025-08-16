class ZCL_HTTP_GETWEIGHT definition
  public
  create public .

public section.

  interfaces IF_HTTP_SERVICE_EXTENSION .
protected section.
private section.
ENDCLASS.



CLASS ZCL_HTTP_GETWEIGHT IMPLEMENTATION.


  method IF_HTTP_SERVICE_EXTENSION~HANDLE_REQUEST.

     CASE request->get_method( ).
      WHEN CONV string( if_web_http_client=>post ).

        DATA lv_client TYPE REF TO if_web_http_client.

        DATA(plant) = request->get_form_field( `Plant` ).

        SELECT SINGLE FROM ztable_plant
        FIELDS weightpath
        WHERE plant_code = @plant
        INTO @DATA(weightpath).



        TRY.
            DATA(dest2) = cl_http_destination_provider=>create_by_url( CONV STRING( weightpath ) ).
            lv_client = cl_web_http_client_manager=>create_by_http_destination( dest2 ).

          CATCH cx_static_check INTO DATA(lv_cx_static_check2).
            response->set_status( i_code = 500 i_reason = 'Internal Server Error' ).
            response->set_text( |Destination creation failed: { lv_cx_static_check2->get_longtext( ) }| ).
            RETURN.
        ENDTRY.

         TRY.
                DATA(lv_response) = lv_client->execute( if_web_http_client=>get ).
                DATA(response_body) = lv_response->get_text( ).
                REPLACE ALL OCCURRENCES OF '"' IN response_body WITH ''.
                response->set_status( i_code = 200 i_reason = 'OK' ).
                response->set_text( response_body ).

         CATCH cx_static_check INTO DATA(lv_cx_static_check).
            response->set_status( i_code = 500 i_reason = 'Internal Server Error' ).
            response->set_text( |HTTP request failed: { lv_cx_static_check->get_longtext( ) }| ).
            RETURN.
         ENDTRY.


        WHEN OTHERS.
        response->set_status( i_code = 405 i_reason = 'Method Not Allowed' ).
        response->set_text( 'Only POST method is supported' ).

     ENDCASE.


  endmethod.
ENDCLASS.
