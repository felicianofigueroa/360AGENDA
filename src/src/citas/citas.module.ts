import { Module } from '@nestjs/common';
import { CitasController } from './citas.controller';
import { CitasService } from './citas.service';
import { RecordatoriosModule } from '../recordatorios/recordatorios.module';

@Module({
  imports: [RecordatoriosModule],
  controllers: [CitasController],
  providers: [CitasService],
})
export class CitasModule {}
