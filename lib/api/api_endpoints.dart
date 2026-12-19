const coreBaseUrl = String.fromEnvironment(
  'XRAI_CORE_BASE_URL',
  defaultValue: 'https://admin.xraidigital.com/api',
);
const mediaBaseUrl = String.fromEnvironment(
  'XRAI_MEDIA_BASE_URL',
  defaultValue: 'https://admin.xraidigital.com/media/',
);
const partnerBaseUrl = String.fromEnvironment(
  'XRAI_PARTNER_BASE_URL',
  defaultValue: 'https://cbackend.xraidigital.com/api',
);

abstract final class AuthEndpoints {
  static const sendRegistrationOtp = '/auth/send_otp';
  static const verifyRegistrationOtp = '/auth/verify_otp';
  static const signup = '/auth/signup';
  static const login = '/auth/login';
  static const sendLoginOtp = '/auth/send_login_otp';
  static const loginWithOtp = '/auth/login_with_otp';
  static const forgotMpin = '/auth/forget_mpin';
  static const updatePassword = '/auth/update_password';
  static const verifySession = '/auth/verify_session';
}

abstract final class UserEndpoints {
  static const userById = '/users/{id}/';
  static const myConsent = '/dpdp-consents/my-consent/';
}

abstract final class PatientEndpoints {
  static const collection = '/patients/';
  static const patientById = '/patients/{id}/';
}

abstract final class CatalogueEndpoints {
  static const serviceGroups = '/service-groups/';
  static const services = '/services/';
  static const offerMaster = '/offer-master/';
  static const locations = '/locations/';
  static const slotMaster = '/slot-master/';
}

abstract final class BookingEndpoints {
  static const lastBooking = '/booking/get_last_booking';
  static const services = '/booking/get_services';
  static const price = '/booking/get_price';
  static const slots = '/booking/get_slots';
  static const save = '/booking/save';
  static const uploadPrescription = '/booking/upload_prescription/{booking_id}';
  static const uploadImage = '/booking/upload_image/{booking_id}';
  static const update = '/booking/update';
  static const patientBookings = '/booking/patient_bookings';
  static const details = '/booking/details/{booking_id}';
  static const allBookings = '/booking/all_bookings';
  static const dashboardStats = '/booking/dashboard_stats';
}

abstract final class TrackingEndpoints {
  static const tracking = '/tracking/';
}

abstract final class PartnerEndpoints {
  static const login = '/campmanager/login/';
  static const packages = '/packages/';
  static const services = '/services/';
  static const families = '/rural-health/families/';
  static const familyById = '/rural-health/families/{id}/';
  static const familyMembers = '/rural-health/members/';
  static const profiles = '/partner-profiles/';
}
