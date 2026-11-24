@Metadata.allowExtensions: true
@Metadata.ignorePropagatedAnnotations: true
@EndUserText: {
  label: '###GENERATED Core Data Service Entity'      
}
@ObjectModel: {
  sapObjectNodeType.name: 'ZDTUSERS'
}
@AccessControl.authorizationCheck: #MANDATORY
define root view entity ZC_DTUSERS
  provider contract transactional_query
  as projection on ZR_DTUSERS as Users
  association [1..1] to ZR_DTUSERS as _BaseEntity on $projection.ID = _BaseEntity.ID
{

  key Users.ID,
  
  @EndUserText.label: 'FirstName'
  @Search.defaultSearchElement: true
  Users.Firstname,
  
  @EndUserText.label: 'LastName'
  @Search.defaultSearchElement: true
  Users.Lastname,
  
  @EndUserText.label: 'Age'
  Users.Age,
  
  @Search.defaultSearchElement: true
  @EndUserText.label: 'Role'
  Users.Role,
  
  @EndUserText.label: 'Salary'
  Users.Salary,
  
  @EndUserText.label: 'Active'
  Users.Active
  
}
