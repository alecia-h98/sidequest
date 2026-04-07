-------------------------------------------------------
--------------------------------------------------
-- START FROM SCRATCH:
DROP TRIGGER IF EXISTS "on_user_update" ON "user";
DROP TABLE IF EXISTS "user";


-------------------------------------------------------
--------------------------------------------------
-- TABLE SCHEMAS:
CREATE TABLE "user" (
  "id" SERIAL PRIMARY KEY,
  "username" VARCHAR (80) UNIQUE NOT NULL,
  "password" VARCHAR (1000) NOT NULL,
  "inserted_at" TIMESTAMPTZ NOT NULL DEFAULT now(),
  "updated_at" TIMESTAMPTZ NOT NULL DEFAULT now()
);



-------------------------------------------------------
--------------------------------------------------
-- SEED DATA:
--   You'll need to actually register users via the application in order to get hashed
--   passwords. Once you've done that, you can modify this INSERT statement to include
--   your dummy users. Be sure to copy/paste their hashed passwords, as well.
--   This is only for development purposes! Here's a commented-out example:
-- INSERT INTO "user"
--   ("username", "password")
--   VALUES
--   ('unicorn10', '$2a$10$oGi81qjXmTh/slGzYOr2fu6NGuCwB4kngsiWQPToNrZf5X8hxkeNG'), --pw: 123
--   ('cactusfox', '$2a$10$8./c/6fB2BkzdIrAUMWOxOlR75kgmbx/JMrMA5gA70c9IAobVZquW'); --pw: 123

CREATE TABLE "user"(
    "id" BIGINT NOT NULL,
    "username" VARCHAR(255) NOT NULL,
    "password" VARCHAR(255) NOT NULL,
    "name" VARCHAR(255) NULL,
    "profile_photo" TEXT NULL,
    "bio" TEXT NULL,
    "location" VARCHAR(255) NULL,
    "current_location" VARCHAR(255) NULL,
    "inserted_at" TIMESTAMP(0) WITH
        TIME zone NOT NULL DEFAULT 'now',
        "updated_at" BIGINT NOT NULL
);
ALTER TABLE
    "user" ADD PRIMARY KEY("id");
ALTER TABLE
    "user" ADD CONSTRAINT "user_username_unique" UNIQUE("username");
CREATE TABLE "quests"(
    "id" BIGINT NOT NULL,
    "user_id" BIGINT NOT NULL,
    "title" VARCHAR(255) NOT NULL,
    "task" TEXT NOT NULL,
    "done" BOOLEAN NOT NULL DEFAULT FALSE,
    "quest_type" BIGINT NOT NULL,
    "created" TIMESTAMP(0) WITH
        TIME zone NOT NULL
);
ALTER TABLE
    "quests" ADD PRIMARY KEY("id");
ALTER TABLE
    "quests" ADD CONSTRAINT "quests_user_id_unique" UNIQUE("user_id");
ALTER TABLE
    "quests" ADD CONSTRAINT "quests_quest_type_unique" UNIQUE("quest_type");
CREATE TABLE "completed_quest"(
    "id" BIGINT NOT NULL,
    "quest_id" BIGINT NOT NULL,
    "trinkets_boo" BOOLEAN NOT NULL DEFAULT FALSE,
    "trinkets" TEXT NULL,
    "trading_cards_boo" BOOLEAN NOT NULL DEFAULT FALSE,
    "trading_cards" TEXT NULL,
    "extra_loot" TEXT NULL,
    "notes" TEXT NULL,
    "completed_at" TIMESTAMP(0) WITH
        TIME zone NOT NULL
);
ALTER TABLE
    "completed_quest" ADD PRIMARY KEY("id");
ALTER TABLE
    "completed_quest" ADD CONSTRAINT "completed_quest_quest_id_unique" UNIQUE("quest_id");
CREATE TABLE "quest_photos"(
    "id" BIGINT NOT NULL,
    "completed_quest_id" BIGINT NOT NULL,
    "cloudinary_link" TEXT NOT NULL,
    "description" VARCHAR(255) NULL,
    "is_archived" BOOLEAN NOT NULL DEFAULT FALSE,
    "inserted_at" TIMESTAMP(0) WITH
        TIME zone NOT NULL
);
ALTER TABLE
    "quest_photos" ADD PRIMARY KEY("id");
ALTER TABLE
    "quest_photos" ADD CONSTRAINT "quest_photos_completed_quest_id_unique" UNIQUE("completed_quest_id");
CREATE TABLE "type"(
    "id" BIGINT NOT NULL,
    "event_type" VARCHAR(255) CHECK
        (
            "event_type" IN(
                'indoor_concert',
                'outdoor_concert'
            )
        ) NOT NULL
);
ALTER TABLE
    "type" ADD PRIMARY KEY("id");
CREATE TABLE "friend_request"(
    "id" BIGINT NOT NULL,
    "follower_id" BIGINT NOT NULL,
    "followee_id" BIGINT NOT NULL,
    "is_accepted" BOOLEAN NOT NULL,
    "created_at" TIMESTAMP(0) WITH
        TIME zone NOT NULL,
        "updated_at" TIMESTAMP(0)
    WITH
        TIME zone NULL
);
ALTER TABLE
    "friend_request" ADD PRIMARY KEY("id");
ALTER TABLE
    "friend_request" ADD CONSTRAINT "friend_request_follower_id_unique" UNIQUE("follower_id");
ALTER TABLE
    "friend_request" ADD CONSTRAINT "friend_request_followee_id_unique" UNIQUE("followee_id");
CREATE TABLE "user_events"(
    "id" BIGINT NOT NULL,
    "user_id" BIGINT NOT NULL,
    "cover_photo" TEXT NULL,
    "title" VARCHAR(255) NOT NULL,
    "description" TEXT NOT NULL,
    "location" VARCHAR(255) NOT NULL,
    "when" VARCHAR(255) NOT NULL,
    "tags" VARCHAR(255) NULL,
    "requirements" VARCHAR(255) NOT NULL,
    "created_at" TIMESTAMP(0) WITH
        TIME zone NOT NULL
);
ALTER TABLE
    "user_events" ADD PRIMARY KEY("id");
ALTER TABLE
    "user_events" ADD CONSTRAINT "user_events_user_id_unique" UNIQUE("user_id");
CREATE TABLE "trinket_swap"(
    "id" BIGINT NOT NULL,
    "user_id" BIGINT NOT NULL,
    "type" VARCHAR(255) CHECK
        (
            "type" IN('trinkets', 'trading_cards', 'kandi')
        ) NULL,
        "day" VARCHAR(255) NOT NULL,
        "description" TEXT NOT NULL,
        "location" TEXT NOT NULL,
        "created_at" TIMESTAMP(0)
    WITH
        TIME zone NOT NULL
);
ALTER TABLE
    "trinket_swap" ADD PRIMARY KEY("id");
ALTER TABLE
    "trinket_swap" ADD CONSTRAINT "trinket_swap_user_id_unique" UNIQUE("user_id");
ALTER TABLE
    "user_events" ADD CONSTRAINT "user_events_user_id_foreign" FOREIGN KEY("user_id") REFERENCES "user"("id");
ALTER TABLE
    "user" ADD CONSTRAINT "user_id_foreign" FOREIGN KEY("id") REFERENCES "friend_request"("followee_id");
ALTER TABLE
    "quests" ADD CONSTRAINT "quests_quest_type_foreign" FOREIGN KEY("quest_type") REFERENCES "type"("id");
ALTER TABLE
    "trinket_swap" ADD CONSTRAINT "trinket_swap_user_id_foreign" FOREIGN KEY("user_id") REFERENCES "user"("id");
ALTER TABLE
    "completed_quest" ADD CONSTRAINT "completed_quest_quest_id_foreign" FOREIGN KEY("quest_id") REFERENCES "quests"("id");
ALTER TABLE
    "quest_photos" ADD CONSTRAINT "quest_photos_completed_quest_id_foreign" FOREIGN KEY("completed_quest_id") REFERENCES "completed_quest"("id");
ALTER TABLE
    "friend_request" ADD CONSTRAINT "friend_request_follower_id_foreign" FOREIGN KEY("follower_id") REFERENCES "user"("id");
ALTER TABLE
    "quests" ADD CONSTRAINT "quests_user_id_foreign" FOREIGN KEY("user_id") REFERENCES "user"("id");
-------------------------------------------------------
--------------------------------------------------
-- AUTOMAGIC UPDATED_AT:

-- Did you know that you can make and execute functions
-- in PostgresQL? Wild, right!? I'm not making this up. Here
-- is proof that I am not making this up:
  -- https://x-team.com/blog/automatic-timestamps-with-postgresql/

-- Create a function that sets a row's updated_at column
-- to NOW():
CREATE OR REPLACE FUNCTION set_updated_at_to_now() -- 👈
RETURNS TRIGGER AS $$
BEGIN
  NEW.updated_at = NOW();
  RETURN NEW;
END;
$$ LANGUAGE plpgsql;

-- Create a trigger on the user table that will execute
-- the set_update_at_to_now function on any rows that
-- have been touched by an UPDATE query:
CREATE TRIGGER on_user_update
BEFORE UPDATE ON "user"
FOR EACH ROW
EXECUTE PROCEDURE set_updated_at_to_now();
