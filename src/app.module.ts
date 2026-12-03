import { Module } from '@nestjs/common';
import { TypeOrmModule } from '@nestjs/typeorm';
import { NegociosModule } from './negocios/negocios.module';
import { ServiciosModule } from './servicios/servicios.module';
import { CitasModule } from './citas/citas.module';
import { RecordatoriosModule } from './recordatorios/recordatorios.module';
import { SuscripcionesModule } from './suscripciones/suscripciones.module';

@Module({
  imports: [
    // TODO lunes 30 nov: ajustar host/usuario/password con tu MySQL local.
    // synchronize: false — las 7 tablas ya las crea miercoles-25-ejecucion.sql.
    TypeOrmModule.forRoot({
      type: 'mysql',
      host: 'localhost',
      port: 3306,
      username: 'root',
      password: '',
      database: 'agenda360',
      autoLoadEntities: true,
      synchronize: false,
    }),
    NegociosModule,
    ServiciosModule,
    CitasModule,
    RecordatoriosModule,
    SuscripcionesModule,
  ],
})
export class AppModule {}
