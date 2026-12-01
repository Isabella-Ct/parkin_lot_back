# docs/

Documentación de pruebas de la API.

- `postman/ParkingLot.postman_collection.json` — colección Postman con **una carpeta por spec** (casos de éxito y de error), ejecutable con Newman:

```bash
newman run docs/postman/ParkingLot.postman_collection.json -e docs/postman/local.postman_environment.json
```

La colección se completa spec por spec (rúbrica C8).
