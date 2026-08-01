use DeviceService

show collections

db.Reparaciones.insertMany([

  {
    IdRepara: 1,

    eventos: [
      {
        descripcion: "Se reemplazó la placa base",
        fecha: "15/06/2025"
      },
      {
        descripcion: "Prueba funcional realizada",
        fecha: "16/06/2025"
      }
    ],

    notasTecnico: [
      {
        texto: "Placa color azul",
        fecha: "15/06/2025"
      }
    ],

    adjuntos: [
      {
        tipo: "imagen",
        url: "http://ejemplo.com/placa1.jpg",
        descripcion: "Imagen de la placa dañada"
      }
    ]
  },

  {
    IdRepara: 2,

    eventos: [
      {
        descripcion: "Se cambio la bateria",
        fecha: "10/06/2025"
      }
    ],

    notasTecnico: [
      {
        texto: "Bateria no funcionaba",
        fecha: "10/06/2025"
      }
    ],

    adjuntos: [
      {
        tipo: "imagen",
        url: "http://ejemplo.com/bateria.jpg",
        descripcion: "Foto de la bateria vieja"
      },
      {
        tipo: "documento",
        url: "http://ejemplo.com/test_bateria.pdf",
        descripcion: "Prueba de la bateria"
      }
    ]
  },

  {
    IdRepara: 3,

    eventos: [
      {
        descripcion: "Se actualizo el firmware",
        fecha: "18/06/2025"
      }
    ],

    notasTecnico: [
      {
        texto: "Firmware corrupto impedía inicio del sistema",
        fecha: "18/06/2025"
      }
    ],

    adjuntos: []
  },

  {
    IdRepara: 4,

    eventos: [
      {
        descripcion: "Cambio de pantalla",
        fecha: "12/06/2025"
      },
      {
        descripcion: "Calibracion de brillo",
        fecha: "13/06/2025"
      }
    ],

    notasTecnico: [
      {
        texto: "Pantalla rota por caida",
        fecha: "12/06/2025"
      }
    ],

    adjuntos: [
      {
        tipo: "imagen",
        url: "http://ejemplo.com/pantalla_rota.jpg",
        descripcion: "Pantalla rota"
      }
    ]
  },

  {
    IdRepara: 5,

    eventos: [
      {
        descripcion: "Limpieza interna",
        fecha: "14/06/2025"
      },
      {
        descripcion: "Cambio de pasta térmica",
        fecha: "14/06/2025"
      }
    ],

    notasTecnico: [
      {
        texto: "Equipo se sobrecalentaba",
        fecha: "14/06/2025"
      }
    ],

    adjuntos: []
  }

])


// parte a

db.Reparaciones.find(
  { IdRepara: 1 }
)

// parte b

db.Reparaciones.find({
  "eventos.descripcion": /placa/i
})

//parte c

db.Reparaciones.find({
  "adjuntos.tipo": "imagen"
})

// parte d    

db.Reparaciones.count({
    "eventos.descripcion": /reemplazo de pieza/i 
})
