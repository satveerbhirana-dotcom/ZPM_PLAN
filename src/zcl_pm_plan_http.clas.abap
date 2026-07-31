CLASS zcl_pm_plan_http DEFINITION
  PUBLIC
  FINAL
  CREATE PUBLIC.

  PUBLIC SECTION.

    TYPES: BEGIN OF ty_plan,
             MaintenancePlan TYPE string,
             BasicStartDate  TYPE string,
             Cycle           TYPE string,
             CycleUnit       TYPE string,
           END OF ty_plan.

    TYPES ty_plans TYPE STANDARD TABLE OF ty_plan WITH DEFAULT KEY.

    TYPES: BEGIN OF ty_request,
             Plans TYPE ty_plans,
           END OF ty_request.

    CLASS-DATA gs_request TYPE ty_request.

    INTERFACES if_http_service_extension.

  PRIVATE SECTION.
    METHODS collect_messages
      IMPORTING
        it_reported TYPE ANY TABLE
      RETURNING
        VALUE(rv_msg) TYPE string.

ENDCLASS.



CLASS ZCL_PM_PLAN_HTTP IMPLEMENTATION.


  METHOD if_http_service_extension~handle_request.

    DATA lv_msg        TYPE string.
    DATA lv_plan       TYPE I_MaintenancePlanTP_2-MaintenancePlan.
    DATA lv_start_date TYPE sy-datum.
    DATA lv_end_date   TYPE sy-datum.
    DATA lv_sch_date   TYPE sy-datum.
    DATA lv_cycle      TYPE i.
    DATA lt_success    TYPE TABLE OF string.
    DATA lt_errors     TYPE TABLE OF string.

    DATA(body) = request->get_text( ).
    xco_cp_json=>data->from_string( body )->write_to( REF #( gs_request ) ).

    IF gs_request-plans IS INITIAL.
      response->set_status( 400 ).
      response->set_text( 'No plans received!' ).
      RETURN.
    ENDIF.

    LOOP AT gs_request-plans INTO DATA(ls_plan).

      lv_plan = |{ ls_plan-maintenanceplan ALPHA = IN }|.

      lv_start_date = ls_plan-basicstartdate.
      lv_end_date   = lv_start_date + 365.
      lv_cycle      = ls_plan-cycle.

      " ---- screen date - cycle = calculated date ----
      IF ls_plan-cycleunit = 'MON'.
        lv_sch_date = lv_start_date - ( lv_cycle * 30 ).
      ELSEIF ls_plan-cycleunit = 'YR'.
        lv_sch_date = lv_start_date - ( lv_cycle * 365 ).
      ELSE.
        lv_sch_date = lv_start_date - ( lv_cycle * 30 ).
      ENDIF.

      " ---- SIRF BasicStartDate UPDATE - Scheduling nahi karenge ----
      MODIFY ENTITIES OF I_MaintenancePlanTP_2
        ENTITY MaintenancePlan
        UPDATE FIELDS (
          BasicStartDate
          SchedulingEndDate
        )
        WITH VALUE #(
          ( MaintenancePlan   = lv_plan
            BasicStartDate    = lv_sch_date
            SchedulingEndDate = lv_end_date
          )
        )
        FAILED   DATA(ls_upd_failed)
        REPORTED DATA(ls_upd_reported)
        MAPPED   DATA(ls_upd_mapped).

      IF ls_upd_failed IS NOT INITIAL.
        lv_msg = collect_messages( it_reported = ls_upd_reported-maintenanceplan ).
        APPEND |Plan { ls_plan-maintenanceplan } Update Failed: { lv_msg }| TO lt_errors.
        CONTINUE.
      ENDIF.

      COMMIT ENTITIES
        RESPONSE OF I_MaintenancePlanTP_2
        FAILED   DATA(lf_upd_failed)
        REPORTED DATA(lr_upd_reported).

      IF lf_upd_failed IS NOT INITIAL.
        APPEND |Plan { ls_plan-maintenanceplan } Update Commit Failed!| TO lt_errors.
        CONTINUE.
      ENDIF.

      APPEND |Plan { ls_plan-maintenanceplan } - Updated Successfully!| TO lt_success.

    ENDLOOP.

    DATA lv_response TYPE string.

    IF lt_success IS NOT INITIAL.
      lv_response = |SUCCESS:{ cl_abap_char_utilities=>newline }|.
      LOOP AT lt_success INTO DATA(lv_s).
        lv_response = |{ lv_response }{ lv_s }{ cl_abap_char_utilities=>newline }|.
      ENDLOOP.
    ENDIF.

    IF lt_errors IS NOT INITIAL.
      lv_response = |{ lv_response }ERRORS:{ cl_abap_char_utilities=>newline }|.
      LOOP AT lt_errors INTO DATA(lv_e).
        lv_response = |{ lv_response }{ lv_e }{ cl_abap_char_utilities=>newline }|.
      ENDLOOP.
      response->set_status( 207 ).
    ELSE.
      response->set_status( 200 ).
    ENDIF.

    response->set_text( lv_response ).

  ENDMETHOD.


  METHOD collect_messages.

    FIELD-SYMBOLS: <ls_line> TYPE any,
                   <lv_msg>  TYPE any.

    LOOP AT it_reported ASSIGNING <ls_line>.
      ASSIGN COMPONENT '%MSG' OF STRUCTURE <ls_line> TO <lv_msg>.
      IF sy-subrc = 0 AND <lv_msg> IS BOUND.
        DATA(lo_msg) = CAST if_message( <lv_msg> ).
        rv_msg = |{ rv_msg }{ lo_msg->get_text( ) } |.
      ENDIF.
    ENDLOOP.

    rv_msg = condense( rv_msg ).

  ENDMETHOD.
ENDCLASS.
