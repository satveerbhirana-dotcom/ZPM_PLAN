@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'PROJ CDS FOR PM IMPROVEMENT PLAN CDS'
@Metadata.ignorePropagatedAnnotations: true
define view entity ZIMPROVEMENT_PLAN_CDS as select from I_MaintenanceOrderDEX as a
left outer join I_TechnicalObjectText as B on (B.TechnicalObject = a.Equipment)  
left outer join I_Equipment as c on (c.Equipment = a.Equipment)    
{
      @UI.lineItem             : [{ position: 30 }]
      @EndUserText.label       : 'Maintenance Order'
    key a.MaintenanceOrder,
       @UI.lineItem             : [{ position: 20 }]
       @EndUserText.label       : 'Machine No.'
        a.Equipment,
         @UI.lineItem             : [{ position: 40 }]
         @EndUserText.label       : 'Causes'
        a.YY1_Causes_ORI,
         @UI.lineItem             : [{ position: 50 }]
         @EndUserText.label       : 'Checkpoint'
        a.YY1_CheckPoint_ORI,
         @UI.lineItem             : [{ position: 60 }]
         @EndUserText.label       : 'Correction'
        a.YY1_Correction_ORI,
         @UI.lineItem             : [{ position: 70 }]
         @EndUserText.label       : 'Incharge'
  
        a.YY1_Incharge_ORI,
         @UI.lineItem             : [{ position: 80 }]
         @EndUserText.label       : 'Observation'
   
        a.YY1_Observation_ORI,
     @UI.lineItem             : [{ position: 90 }]
     @EndUserText.label       : 'Improvement Plan Date'
        a.YY1_PMPlanDate_ORI,
      @UI.lineItem             : [{ position: 100 }]
      @EndUserText.label       : 'Quantity'
        a.YY1_Quantity_ORI,
        @UI.lineItem             : [{ position: 110 }]
        @EndUserText.label       : 'Remark'
        a.YY1_Remark1_ORI,
        @UI.lineItem             : [{ position: 120 }]
        @EndUserText.label       : 'Short Counter'
        a.YY1_ShortCounter_ORI,
        @UI.lineItem             : [{ position: 130 }]
        @EndUserText.label       : 'Running Hour'
        a.YY1_RunningHours_ORI,
        @UI.lineItem             : [{ position: 140 }]
        @EndUserText.label       : 'Specification'
        a.YY1_Specification1_ORI,
        @UI.lineItem             : [{ position: 150 }]
        @EndUserText.label       : 'Used Spare Parts Code'
        a.YY1_UsedSparePartsCode_ORI,
        @UI.lineItem             : [{ position: 160 }]
        @EndUserText.label       : 'Actual Date'
        a.MaintOrderReferenceDate,
        @UI.lineItem             : [{ position: 10 }]
       @UI.selectionField       : [{position: 10 }]
         @Consumption.valueHelpDefinition: [ { entity:  { name:    'ZMACHINE_NAME_CDS', element: 'Machine Name' } }]
       @EndUserText.label       : 'Machine Name'
        B.TechnicalObjectDescription,
         @UI.lineItem             : [{ position: 170 }]
         @EndUserText.label       : 'Incharge'
        c.YY1_Incharge1_IEQ,
         @UI.lineItem             : [{ position: 180 }]
         @EndUserText.label       : 'Difference Days'
        dats_days_between( a.YY1_PMPlanDate_ORI, a.MaintOrderReferenceDate ) as DifferenceDays
             
}

where a.MaintenanceOrderType = 'YA03'
