export interface Note {
  id: string;
  title: string;
  content: string;
  isPinned: boolean;
  isFavorite: boolean;
  colorValue?: number | null;
  folderId?: string | null;
  userId: string;
  tags: string[];
  createdAt: Date;
  updatedAt: Date;
}
