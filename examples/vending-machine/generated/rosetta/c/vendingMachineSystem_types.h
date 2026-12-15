#ifndef VENDINGMACHINESYSTEM_TYPES_H
#define VENDINGMACHINESYSTEM_TYPES_H

#include <stdbool.h>
#include <stdint.h>

typedef enum { VENDING_MACHINE_PRODUCT_COLA, VENDING_MACHINE_PRODUCT_WATER } vending_machine_product_t;
static const char *const vending_machine_product_names[] = { "cola", "water" };

typedef struct {
  int32_t value;
} vending_machine_coin_t;

typedef struct {
  vending_machine_product_t product;
} vending_machine_selection_t;

typedef struct {
  vending_machine_product_t product;
  int32_t change;
} vending_machine_dispensed_t;

typedef union { char none; vending_machine_coin_t Coin; vending_machine_dispensed_t Dispensed; vending_machine_selection_t Selection; } sysmlc_payload_t;

#endif /* VENDINGMACHINESYSTEM_TYPES_H */
