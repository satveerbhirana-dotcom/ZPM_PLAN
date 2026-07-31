@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'PROJ CDS FOR PM MACHINE NAME'
@Metadata.ignorePropagatedAnnotations: true
define view entity ZMACHINE_NAME_CDS as select from I_TechnicalObjectText as a 
left outer join I_Equipment as B on (B.Equipment = a.TechnicalObject)
{
    key a.TechnicalObjectDescription
}

where B.EquipmentCategory = 'M'
    
