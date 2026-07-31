CLASS zcl_pm_plan_auto_inactivate DEFINITION
  PUBLIC
  FINAL
  CREATE PUBLIC.

  PUBLIC SECTION.
    INTERFACES if_oo_adt_classrun.

  PRIVATE SECTION.
    CONSTANTS gc_status_inactive TYPE j_estat VALUE 'I0076'.

    METHODS process_expired_plans
      IMPORTING
        out TYPE REF TO if_oo_adt_classrun_out OPTIONAL.

    METHODS collect_messages
      IMPORTING
        it_reported TYPE ANY TABLE
      RETURNING
        VALUE(rv_msg) TYPE string.

ENDCLASS.



CLASS ZCL_PM_PLAN_AUTO_INACTIVATE IMPLEMENTATION.


  METHOD if_oo_adt_classrun~main.
    process_expired_plans( out = out ).
  ENDMETHOD.


  METHOD process_expired_plans.

    DATA lv_msg TYPE string.

    " ---- Saare plans dhundo jinki SchedulingEndDate nikal chuki hai AUR jo abhi I0076 (Inactive) nahi hain ----
    SELECT MaintenancePlan, SchedulingEndDate, SystemStatus
      FROM I_MaintenancePlanTP_2
      WHERE SchedulingEndDate < @sy-datum
        AND SystemStatus <> @gc_status_inactive
      INTO TABLE @DATA(lt_expired_plans).

    IF lt_expired_plans IS INITIAL.
      IF out IS BOUND.
        out->write( 'Koi bhi expired plan nahi mila.' ).
      ENDIF.
      RETURN.
    ENDIF.

    LOOP AT lt_expired_plans INTO DATA(ls_plan).

      " ---- Step 1: Plan ko Inactive (I0076) karo ----
      MODIFY ENTITIES OF I_MaintenancePlanTP_2
        ENTITY MaintenancePlan
        EXECUTE SetMaintPlanStatusToInactive
        FROM VALUE #( ( MaintenancePlan = ls_plan-MaintenancePlan ) )
        FAILED   DATA(ls_inactive_failed)
        REPORTED DATA(ls_inactive_reported).

      IF ls_inactive_failed IS NOT INITIAL.
        lv_msg = collect_messages( it_reported = ls_inactive_reported-maintenanceplan ).
        IF out IS BOUND.
          out->write( |Plan { ls_plan-MaintenancePlan } Inactive (I0076) Failed: { lv_msg }| ).
        ENDIF.
        CONTINUE.
      ENDIF.

      COMMIT ENTITIES
        RESPONSE OF I_MaintenancePlanTP_2
        FAILED   DATA(lf_inactive_failed)
        REPORTED DATA(lr_inactive_reported).

      IF lf_inactive_failed IS NOT INITIAL.
        IF out IS BOUND.
          out->write( |Plan { ls_plan-MaintenancePlan } Inactive Commit Failed!| ).
        ENDIF.
        CONTINUE.
      ENDIF.

      " ---- Step 2: Plan ko Marked for Deletion karo ----
      MODIFY ENTITIES OF I_MaintenancePlanTP_2
        ENTITY MaintenancePlan
        EXECUTE SetMainPlanStsToMrkdForDeltn
        FROM VALUE #( ( MaintenancePlan = ls_plan-MaintenancePlan ) )
        FAILED   DATA(ls_del_failed)
        REPORTED DATA(ls_del_reported).

      IF ls_del_failed IS NOT INITIAL.
        lv_msg = collect_messages( it_reported = ls_del_reported-maintenanceplan ).
        IF out IS BOUND.
          out->write( |Plan { ls_plan-MaintenancePlan } Deletion Flag Failed: { lv_msg }| ).
        ENDIF.
        CONTINUE.
      ENDIF.

      COMMIT ENTITIES
        RESPONSE OF I_MaintenancePlanTP_2
        FAILED   DATA(lf_del_failed)
        REPORTED DATA(lr_del_reported).

      IF lf_del_failed IS NOT INITIAL.
        IF out IS BOUND.
          out->write( |Plan { ls_plan-MaintenancePlan } Deletion Commit Failed!| ).
        ENDIF.
        CONTINUE.
      ENDIF.

      IF out IS BOUND.
        out->write( |Plan { ls_plan-MaintenancePlan } - Status I0076 (Inactive) + Marked for Deletion - Success!| ).
      ENDIF.

    ENDLOOP.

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
