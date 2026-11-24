@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'DERMM Equipment'

define root view entity ZI_DERMM_EQUIPMENT
  as select from zdermm_eqp

  composition [0..*] of ZI_DERMM_MAINTENANCE as _Maintenance
{
  key equipment_uuid       as EquipmentUUID,

      equipment_id         as EquipmentID,
      equipment_type       as EquipmentType,
      model                as Model,
      serial_number        as SerialNumber,

      unit_code            as UnitCode,
      location              as Location,

      status                as Status,
      criticality           as Criticality,

      readiness_percentage  as ReadinessPercentage,

      last_service_date    as LastServiceDate,
      next_service_date    as NextServiceDate,

      created_by            as CreatedBy,
      created_at            as CreatedAt,
      last_changed_by      as LastChangedBy,
      last_changed_at      as LastChangedAt,
      local_last_changed_at as LocalLastChangedAt,

      _Maintenance
}
