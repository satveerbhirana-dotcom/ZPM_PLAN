@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'CDS FOR ZPM EXECUTE TABLE CDS'
define root view entity ZPM_EXECUTE_TAB_CDS
  as select from zpm_execute_tab
{
    key plannumber as Plannumber,
    zmonth as Zmonth,
    deleteflag as Deleteflag
}
