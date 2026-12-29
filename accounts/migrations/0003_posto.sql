-- One plays from one place at a time. 0 is a browser that is inside but does
-- not play, 1 plays, 2 was sent out because the same person began elsewhere:
-- its row stays until it ends, to say why. Whoever is inside today plays.
ALTER TABLE sessioni ADD COLUMN gioca INTEGER NOT NULL DEFAULT 1;
