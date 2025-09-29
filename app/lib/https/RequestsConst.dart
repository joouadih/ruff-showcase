class RequestsConst {
  static final API_URL = "http://192.168.1.199:5000/api/";
  static final DOMAIN_URL = "http://192.168.1.199:5000/";

  // AUTH ENDPOINTS
  final API_AUTH_VERIFY = '${API_URL}auth/verify';
  final API_AUTH_LOGIN = '${API_URL}auth/login';

  // SWIPE ENDPOINTS
  final API_SWIPE_LIKE = '${API_URL}swipe/';
  final API_SWIPE_NEARBY = '${API_URL}swipe/nearby';

  // DOG ENDPOINTS
  final API_DOG_CREATE = '${API_URL}dog/';

  // PROFILE ENDPOINT
  final API_PROFILE_INFO = '${API_URL}profile/';
}
