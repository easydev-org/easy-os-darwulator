#include <stddef.h>
#include <stdint.h>
#include <stdlib.h>
void *CLLocationManagerCreate(void) { return calloc(1, 8); }
void *CLLocationCoordinate2DMake(double lat, double lon) { return calloc(1, 16); }
