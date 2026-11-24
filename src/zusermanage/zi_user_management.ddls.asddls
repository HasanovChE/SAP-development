@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'User Management View'
@Metadata.allowExtensions: true
define root view entity ZI_USER_MANAGEMENT
  as select from zdt_users as Users
{
 key id as Id,
 firstname as Firstname,
 lastname as Lastname,
 age as Age,
 salary as Salary,
 active as Active,
 role as Role,
 @Semantics.systemDateTime.createdAt: true
 last_changed_at as LastChangedAt,
 @Semantics.systemDateTime.localInstanceLastChangedAt: true
 local_last_changes_at as LocalLastChangesAt
 }
 