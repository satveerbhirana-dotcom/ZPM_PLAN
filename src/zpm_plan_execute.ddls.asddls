@AbapCatalog.sqlViewName: 'ZPM_PLAN1'
@AbapCatalog.compiler.compareFilter: true
@AbapCatalog.preserveKey: true
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'ZPM PLAN Execute'
@Metadata.ignorePropagatedAnnotations: true
define view ZPM_PLAN_EXECUTE as select from I_MaintenancePlanBasic as a

left outer join I_MaintenanceItem as D on D.MaintenancePlan = a.MaintenancePlan
left outer join I_MaintenanceTaskList as C on C.TaskListGroup = D.TaskListGroup
left outer join I_TechnicalObject as B on B.Equipment = D.Equipment
left outer join zmailrecordmail as e on a.MaintenancePlan = e.maintenanceplan
left outer join ZPM_EXECUTE_TAB_CDS as f on (f.Plannumber = a.MaintenancePlan)

{
  
    
    key a.MaintenancePlan,
       
        a.YY1_PlanningMonth_MTP,
        a.YY1_Frequency_MTP,
        a.YY1_Location1_MTP,
        a.YY1_Incharge2_MTP,
        B.TechnicalObjectDescription,
        D.TaskListGroup,
        C.TaskListDesc,
        D.MaintenancePlanningPlant,
        D.Equipment,
        a.SchedulingEndDate,
        a.BasicStartDate,
        a.YY1_Remark1_MTP,
        a.YY1_Overhauling_MTP,
        f.Deleteflag   
}
where a.YY1_PlanningMonth_MTP <> ''  and e.maintenanceplan is null
