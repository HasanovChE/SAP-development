@AccessControl.authorizationCheck: #MANDATORY
@Metadata.allowExtensions: true
@ObjectModel.sapObjectNodeType.name: 'ZDTUSERS'
@EndUserText.label: '###GENERATED Core Data Service Entity'
define root view entity ZR_DTUSERS
  as select from ZDT_USERS
{
  key id as ID,
  firstname as Firstname,
  lastname as Lastname,
  age as Age,
  salary as Salary,
  active as Active,
  role as Role
}
