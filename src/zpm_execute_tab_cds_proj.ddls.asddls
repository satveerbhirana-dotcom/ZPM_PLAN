@EndUserText.label: 'PROJ CDS FOR ZPM EXECUTE TABLE CDS'
@AccessControl.authorizationCheck: #NOT_REQUIRED
define root view entity ZPM_EXECUTE_TAB_CDS_PROJ
  provider contract transactional_query
  as projection on ZPM_EXECUTE_TAB_CDS
{
    key Plannumber,
    Zmonth,
    Deleteflag
}
