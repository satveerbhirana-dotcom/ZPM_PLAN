@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Maintenance plan no'
@Metadata.ignorePropagatedAnnotations: true
define view entity ZMaintenanceplan as select from I_TechnicalObject as a
left outer join I_MaintenanceItem as b on b.Equipment = a.TechnicalObject
{
   key  a.TechnicalObject,
     max(  b.MaintenancePlan ) as MaintenancePlan
//       max(b.CreationDate) as CreationDate
}
group by
    a.Equipment,
    a.TechnicalObject
//    b.CreationDate,
//    b.MaintenancePlan
