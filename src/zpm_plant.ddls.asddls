@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'pm_plant'
@Metadata.ignorePropagatedAnnotations: true
define view entity zpm_plant as select from I_Plant  

{   
    key Plant
}
where Plant ='1100' or Plant = '2100' 
       
group by 
Plant
