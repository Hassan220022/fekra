-- Insert default categories for new users
-- This will be handled by a trigger when a new user signs up

CREATE OR REPLACE FUNCTION create_default_categories_for_user()
RETURNS TRIGGER AS $$
BEGIN
  -- Insert default categories for the new user
  INSERT INTO categories (user_id, name, description, color, icon, is_default) VALUES
    (NEW.id, 'Mobile App', 'Mobile application ideas', 4280391926, 'phone_android', true), -- 0xFF3B82F6
    (NEW.id, 'Web App', 'Web application ideas', 4279834497, 'web', true), -- 0xFF10B981
    (NEW.id, 'Business', 'Business and startup ideas', 4293984267, 'business', true), -- 0xFFF59E0B
    (NEW.id, 'Productivity', 'Productivity and workflow ideas', 4286578678, 'productivity_up', true), -- 0xFF8B5CF6
    (NEW.id, 'AI/ML', 'Artificial Intelligence and Machine Learning ideas', 4293467289, 'psychology', true); -- 0xFFEC4899
  
  RETURN NEW;
END;
$$ LANGUAGE plpgsql SECURITY DEFINER;

-- Create trigger to automatically create default categories for new users
CREATE TRIGGER create_default_categories_trigger
  AFTER INSERT ON auth.users
  FOR EACH ROW
  EXECUTE FUNCTION create_default_categories_for_user();

-- Create function to handle user profile creation
CREATE OR REPLACE FUNCTION handle_new_user()
RETURNS TRIGGER AS $$
BEGIN
  INSERT INTO profiles (id, email, full_name, provider)
  VALUES (
    NEW.id,
    NEW.email,
    COALESCE(NEW.raw_user_meta_data->>'full_name', NEW.raw_user_meta_data->>'name'),
    COALESCE(NEW.raw_user_meta_data->>'provider', 'email')
  );
  RETURN NEW;
END;
$$ LANGUAGE plpgsql SECURITY DEFINER;

-- Create trigger to automatically create profile for new users
CREATE TRIGGER handle_new_user_trigger
  AFTER INSERT ON auth.users
  FOR EACH ROW
  EXECUTE FUNCTION handle_new_user();