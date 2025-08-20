-- Create storage bucket for audio files
INSERT INTO storage.buckets (id, name, public) 
VALUES ('audio-files', 'audio-files', false);

-- Create storage policies for audio files
CREATE POLICY "Users can view their own audio files" ON storage.objects
  FOR SELECT USING (
    bucket_id = 'audio-files' AND 
    auth.uid()::text = (storage.foldername(name))[1]
  );

CREATE POLICY "Users can upload their own audio files" ON storage.objects
  FOR INSERT WITH CHECK (
    bucket_id = 'audio-files' AND 
    auth.uid()::text = (storage.foldername(name))[1]
  );

CREATE POLICY "Users can update their own audio files" ON storage.objects
  FOR UPDATE USING (
    bucket_id = 'audio-files' AND 
    auth.uid()::text = (storage.foldername(name))[1]
  );

CREATE POLICY "Users can delete their own audio files" ON storage.objects
  FOR DELETE USING (
    bucket_id = 'audio-files' AND 
    auth.uid()::text = (storage.foldername(name))[1]
  );

-- Create function to clean up audio files when ideas are deleted
CREATE OR REPLACE FUNCTION cleanup_audio_files()
RETURNS TRIGGER AS $$
BEGIN
  -- Delete associated audio file from storage if it exists
  IF OLD.audio_file_path IS NOT NULL THEN
    PERFORM storage.delete_object('audio-files', OLD.audio_file_path);
  END IF;
  
  RETURN OLD;
END;
$$ LANGUAGE plpgsql SECURITY DEFINER;

-- Create trigger to cleanup audio files when ideas are deleted
CREATE TRIGGER cleanup_audio_files_trigger
  BEFORE DELETE ON ideas
  FOR EACH ROW
  EXECUTE FUNCTION cleanup_audio_files();