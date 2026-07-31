@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'PLANT F4'
@Metadata.ignorePropagatedAnnotations: true
//define view entity ZPLANT_AND_ST_F4 as select from I_Equipment as A
//left outer join I_TechnicalObject as B on B.Equipment = A.Equipment
define view entity ZPLANT_AND_ST_F4 as select distinct  from I_TechnicalObject 
//left outer join I_Equipment as b on b.Plant = a.Plant 
//left outer join I_TechnicalObject as c on (a.Plant = c.MaintenancePlanningPlant)

{   
    key MaintenancePlanningPlant,
    key YY1_Incharge1_IEQ,
    key Equipment,
    key IsDeleted 
}
where MaintenancePlanningPlant ='1100' or MaintenancePlanningPlant = '2100' and YY1_Incharge1_IEQ = '' and IsDeleted = 'X'
       
