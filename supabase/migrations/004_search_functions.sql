-- Create full-text search function for ideas
CREATE OR REPLACE FUNCTION search_ideas(
  search_query TEXT,
  user_uuid UUID DEFAULT auth.uid()
)
RETURNS TABLE (
  id UUID,
  title TEXT,
  transcript TEXT,
  summary TEXT,
  category_ids TEXT[],
  status TEXT,
  created_at TIMESTAMP WITH TIME ZONE,
  updated_at TIMESTAMP WITH TIME ZONE,
  rank REAL
) AS $$
BEGIN
  RETURN QUERY
  SELECT 
    i.id,
    i.title,
    i.transcript,
    i.summary,
    i.category_ids,
    i.status,
    i.created_at,
    i.updated_at,
    ts_rank(
      to_tsvector('english', i.title || ' ' || i.transcript || ' ' || COALESCE(i.summary, '')),
      plainto_tsquery('english', search_query)
    ) as rank
  FROM ideas i
  WHERE 
    i.user_id = user_uuid
    AND (
      to_tsvector('english', i.title || ' ' || i.transcript || ' ' || COALESCE(i.summary, ''))
      @@ plainto_tsquery('english', search_query)
    )
  ORDER BY rank DESC, i.created_at DESC;
END;
$$ LANGUAGE plpgsql SECURITY DEFINER;

-- Create function to get ideas by category
CREATE OR REPLACE FUNCTION get_ideas_by_category(
  category_id_param TEXT,
  user_uuid UUID DEFAULT auth.uid()
)
RETURNS TABLE (
  id UUID,
  title TEXT,
  transcript TEXT,
  summary TEXT,
  category_ids TEXT[],
  status TEXT,
  created_at TIMESTAMP WITH TIME ZONE,
  updated_at TIMESTAMP WITH TIME ZONE
) AS $$
BEGIN
  RETURN QUERY
  SELECT 
    i.id,
    i.title,
    i.transcript,
    i.summary,
    i.category_ids,
    i.status,
    i.created_at,
    i.updated_at
  FROM ideas i
  WHERE 
    i.user_id = user_uuid
    AND category_id_param = ANY(i.category_ids)
  ORDER BY i.created_at DESC;
END;
$$ LANGUAGE plpgsql SECURITY DEFINER;

-- Create function to get user statistics
CREATE OR REPLACE FUNCTION get_user_stats(
  user_uuid UUID DEFAULT auth.uid()
)
RETURNS JSON AS $$
DECLARE
  result JSON;
BEGIN
  SELECT json_build_object(
    'total_ideas', (SELECT COUNT(*) FROM ideas WHERE user_id = user_uuid),
    'completed_ideas', (SELECT COUNT(*) FROM ideas WHERE user_id = user_uuid AND status = 'completed'),
    'draft_ideas', (SELECT COUNT(*) FROM ideas WHERE user_id = user_uuid AND status = 'draft'),
    'total_categories', (SELECT COUNT(*) FROM categories WHERE user_id = user_uuid),
    'ideas_this_week', (
      SELECT COUNT(*) FROM ideas 
      WHERE user_id = user_uuid 
      AND created_at >= date_trunc('week', NOW())
    ),
    'ideas_this_month', (
      SELECT COUNT(*) FROM ideas 
      WHERE user_id = user_uuid 
      AND created_at >= date_trunc('month', NOW())
    )
  ) INTO result;
  
  RETURN result;
END;
$$ LANGUAGE plpgsql SECURITY DEFINER;

-- Create indexes for full-text search
CREATE INDEX idx_ideas_search ON ideas USING GIN(to_tsvector('english', title || ' ' || transcript || ' ' || COALESCE(summary, '')));

-- Create function to update search index when ideas are modified
CREATE OR REPLACE FUNCTION update_idea_search_index()
RETURNS TRIGGER AS $$
BEGIN
  -- This trigger will automatically update the search index
  -- The GIN index will handle this automatically, but we can add custom logic here if needed
  RETURN NEW;
END;
$$ LANGUAGE plpgsql;

-- Create trigger for search index updates
CREATE TRIGGER update_idea_search_index_trigger
  AFTER INSERT OR UPDATE ON ideas
  FOR EACH ROW
  EXECUTE FUNCTION update_idea_search_index();