@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'location'
@Metadata.ignorePropagatedAnnotations: true
define view entity zlocation as select from I_TechnicalObject  

{   
      key MaintenancePlanningPlant  as plant,
    key YY1_Incharge1_IEQ   as location,
    key IsDeleted as Deleted
    
        
}
//where MaintenancePlanningPlant ='1100' or MaintenancePlanningPlant = '2100' or YY1_Incharge1_IEQ = ''

where ( MaintenancePlanningPlant = '1100'
     or MaintenancePlanningPlant = '2100' )
  and YY1_Incharge1_IEQ is not null
  and YY1_Incharge1_IEQ <> '' 
       
group by 
MaintenancePlanningPlant ,
YY1_Incharge1_IEQ,
IsDeleted 
