/// Development switch. When true, catalog services return local mock data
/// instead of calling the backend. Keep false in normal builds so failures
/// surface as error states with a retry action.
const bool kUseMockData = false;
