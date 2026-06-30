import { PrismaClient } from '@prisma/client';
import { NoteRepository } from '../../domain/repositories/note.repository';
import { Note } from '../../domain/entities/note.entity';

export class PrismaNoteRepository implements NoteRepository {
  private prisma: PrismaClient;

  constructor() {
    this.prisma = new PrismaClient();
  }

  private mapToEntity(prismaNote: any): Note {
    return {
      id: prismaNote.id,
      title: prismaNote.title,
      content: prismaNote.content,
      isPinned: prismaNote.isPinned,
      isFavorite: prismaNote.isFavorite,
      colorValue: prismaNote.colorValue,
      folderId: prismaNote.folderId,
      userId: prismaNote.userId,
      tags: prismaNote.tags?.map((t: any) => t.name) || [],
      createdAt: prismaNote.createdAt,
      updatedAt: prismaNote.updatedAt,
    };
  }

  async findById(id: string): Promise<Note | null> {
    const note = await this.prisma.note.findUnique({
      where: { id },
      include: { tags: true },
    });
    return note ? this.mapToEntity(note) : null;
  }

  async findAll(userId: string, filters?: any): Promise<Note[]> {
    const notes = await this.prisma.note.findMany({
      where: { userId, ...filters },
      include: { tags: true },
      orderBy: { updatedAt: 'desc' },
    });
    return notes.map(this.mapToEntity);
  }

  async create(data: any): Promise<Note> {
    const { tags, ...rest } = data;
    const note = await this.prisma.note.create({
      data: {
        ...rest,
        tags: {
          connectOrCreate: tags?.map((name: string) => ({
            where: { name_userId: { name, userId: data.userId } },
            create: { name, userId: data.userId },
          })),
        },
      },
      include: { tags: true },
    });
    return this.mapToEntity(note);
  }

  async update(id: string, data: any): Promise<Note> {
    const { tags, ...rest } = data;
    const updateData: any = { ...rest };

    if (tags) {
      updateData.tags = {
        set: [],
        connectOrCreate: tags.map((name: string) => ({
          where: { name_userId: { name, userId: data.userId } },
          create: { name, userId: data.userId },
        })),
      };
    }

    const note = await this.prisma.note.update({
      where: { id },
      data: updateData,
      include: { tags: true },
    });
    return this.mapToEntity(note);
  }

  async delete(id: string): Promise<void> {
    await this.prisma.note.delete({ where: { id } });
  }

  async search(userId: string, query: string): Promise<Note[]> {
    const notes = await this.prisma.note.findMany({
      where: {
        userId,
        OR: [
          { title: { contains: query, mode: 'insensitive' } },
          { content: { contains: query, mode: 'insensitive' } },
        ],
      },
      include: { tags: true },
    });
    return notes.map(this.mapToEntity);
  }

  async toggleFavorite(id: string): Promise<Note> {
    const current = await this.prisma.note.findUnique({ where: { id } });
    const note = await this.prisma.note.update({
      where: { id },
      data: { isFavorite: !current?.isFavorite },
      include: { tags: true },
    });
    return this.mapToEntity(note);
  }

  async togglePin(id: string): Promise<Note> {
    const current = await this.prisma.note.findUnique({ where: { id } });
    const note = await this.prisma.note.update({
      where: { id },
      data: { isPinned: !current?.isPinned },
      include: { tags: true },
    });
    return this.mapToEntity(note);
  }
}
