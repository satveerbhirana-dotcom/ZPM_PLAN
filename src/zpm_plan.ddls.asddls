@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'CDS FOR PLAN LOGIC DATA'
@Metadata.ignorePropagatedAnnotations: true
define view entity ZPM_PLAN as select from  I_Plant as a
left outer join I_TechnicalObject as C on C.MaintenancePlanningPlant = a.Plant
//left outer join I_MaintenanceTaskList as D on D.Plant = a.Plant
left outer join I_WorkCenter as e on e.WorkCenterInternalID = C.WorkCenterInternalID 
//left outer join ZMaintenanceplan as f on f.Equipment = a.Equipment
left outer join I_MaintenanceTaskList as g on g.Equipment = C.TechnicalObject
left outer join I_MaintenancePlanBasic as I on C.Equipment = I.Equipment

{
    key C.Equipment,
    key C.MaintenancePlanningPlant,
       C.TechnicalObjectDescription,
       C.MaintenancePlannerGroup,
       cast(C.FunctionalLocation as abap.char( 40 ) ) as FunctionalLocation,
       e.WorkCenter,
     //  C.MaintenancePlanningPlant,
       C.YY1_Incharge1_IEQ,
    //   f.MaintenancePlan,
       g.TaskListGroup,
       g.TaskListDesc,
       I.MaintenancePlan,
       I.YY1_PlanningMonth_MTP
       
       
      
       }
where g.TaskListType = 'E'
