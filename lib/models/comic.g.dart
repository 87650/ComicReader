// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'comic.dart';

// **************************************************************************
// TypeAdapterGenerator
// **************************************************************************

class ComicAdapter extends TypeAdapter<Comic> {
  @override
  final int typeId = 0;

  @override
  Comic read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return Comic(
      filePath: fields[0] as String,
      name: fields[1] as String,
      lastPage: fields[2] as int,
      scaleMode: fields[3] as ScaleMode,
    );
  }

  @override
  void write(BinaryWriter writer, Comic obj) {
    writer
      ..writeByte(4)
      ..writeByte(0)
      ..write(obj.filePath)
      ..writeByte(1)
      ..write(obj.name)
      ..writeByte(2)
      ..write(obj.lastPage)
      ..writeByte(3)
      ..write(obj.scaleMode);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is ComicAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}

class ScaleModeAdapter extends TypeAdapter<ScaleMode> {
  @override
  final int typeId = 1;

  @override
  ScaleMode read(BinaryReader reader) {
    switch (reader.readByte()) {
      case 0:
        return ScaleMode.fitWidth;
      case 1:
        return ScaleMode.fitHeight;
      case 2:
        return ScaleMode.contain;
      default:
        return ScaleMode.fitWidth;
    }
  }

  @override
  void write(BinaryWriter writer, ScaleMode obj) {
    switch (obj) {
      case ScaleMode.fitWidth:
        writer.writeByte(0);
        break;
      case ScaleMode.fitHeight:
        writer.writeByte(1);
        break;
      case ScaleMode.contain:
        writer.writeByte(2);
        break;
    }
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is ScaleModeAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}
