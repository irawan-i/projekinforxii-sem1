-- Back up the database first. Apply once to the existing schema as an administrator.
CREATE TABLE tags (
  id INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
  slug VARCHAR(32) NOT NULL UNIQUE,
  kind ENUM('topic','language') NOT NULL,
  sort_order INT NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;
INSERT INTO tags(slug,kind,sort_order) VALUES
 ('school-life','topic',1),('society','topic',2),('technology','topic',3),
 ('environment','topic',4),('club-news','topic',5),
 ('english','language',6),('b-indo','language',7);
CREATE TABLE discussion_tags (
  discussion_id INT UNSIGNED NOT NULL,
  tag_id INT UNSIGNED NOT NULL,
  PRIMARY KEY (discussion_id,tag_id),
  FOREIGN KEY (discussion_id) REFERENCES discussions(id) ON DELETE CASCADE,
  FOREIGN KEY (tag_id) REFERENCES tags(id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;
INSERT INTO discussion_tags(discussion_id,tag_id)
 SELECT d.id,t.id FROM discussions d JOIN tags t ON t.slug = CASE d.category
 WHEN 'School life' THEN 'school-life' WHEN 'Society' THEN 'society'
 WHEN 'Technology' THEN 'technology' WHEN 'Environment' THEN 'environment'
 WHEN 'Club news' THEN 'club-news' END;
-- Existing language is unknown; English is a reversible default, not detection.
INSERT INTO discussion_tags(discussion_id,tag_id)
 SELECT d.id,t.id FROM discussions d JOIN tags t ON t.slug='english';
