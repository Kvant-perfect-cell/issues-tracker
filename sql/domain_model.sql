CREATE TABLE users (
    id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    display_name VARCHAR(255) NOT NULL CHECK (LENGTH(TRIM(display_name)) > 0),
    email VARCHAR(254) NOT NULL UNIQUE CHECK (email = LOWER(email)),
    password_hash TEXT NOT NULL
);

CREATE TABLE projects (
    id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    display_name VARCHAR(255) NOT NULL CHECK (LENGTH(TRIM(display_name)) > 0),
    description TEXT,
    created_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE project_memberships (
    user_id BIGINT NOT NULL REFERENCES users(id),
    project_id BIGINT NOT NULL REFERENCES projects(id) ON DELETE CASCADE,
    role VARCHAR(20) NOT NULL CHECK (role IN ('Owner', 'Member')),

    PRIMARY KEY (user_id, project_id)
);

CREATE UNIQUE INDEX unique_project_owner
ON project_memberships (project_id)
WHERE role = 'Owner';

CREATE INDEX idx_project_memberships_project
ON project_memberships (project_id);

CREATE TABLE invitations (
    project_id BIGINT NOT NULL REFERENCES projects(id) ON DELETE CASCADE,
    invited_user_id BIGINT NOT NULL REFERENCES users(id),
    
    PRIMARY KEY (project_id, invited_user_id)
);

CREATE INDEX idx_invitations_invited_user
ON invitations (invited_user_id);

CREATE TABLE tabs (
    id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    project_id BIGINT NOT NULL REFERENCES projects(id) ON DELETE CASCADE,
    display_name VARCHAR(255) NOT NULL,
    description TEXT,
    created_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,
    position INTEGER NOT NULL CHECK (position >= 0),

    CONSTRAINT unique_tab_position
    UNIQUE (project_id, position)
    DEFERRABLE INITIALLY IMMEDIATE
);

CREATE TABLE sections (
    id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    tab_id BIGINT NOT NULL REFERENCES tabs(id) ON DELETE CASCADE,
    display_name VARCHAR(255) NOT NULL,
    description TEXT,
    created_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,
    position INTEGER NOT NULL CHECK (position >= 0),

    CONSTRAINT unique_section_position
    UNIQUE (tab_id, position)
    DEFERRABLE INITIALLY IMMEDIATE
);

CREATE TABLE tasks (
    id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    section_id BIGINT NOT NULL REFERENCES sections(id) ON DELETE CASCADE,
    display_name VARCHAR(255) NOT NULL,
    description TEXT,
    created_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,
    created_by BIGINT NOT NULL REFERENCES users(id),
    deadline TIMESTAMPTZ,
    status VARCHAR(20) DEFAULT 'To-Do' NOT NULL CHECK (status IN ('To-Do', 'In Progress', 'Done', 'Abandoned')),
    position INTEGER NOT NULL CHECK (position >= 0),

    CONSTRAINT unique_task_position
    UNIQUE (section_id, position)
    DEFERRABLE INITIALLY IMMEDIATE
);

CREATE TABLE task_participants (
    task_id BIGINT NOT NULL REFERENCES tasks(id) ON DELETE CASCADE,
    user_id BIGINT NOT NULL REFERENCES users(id),
    status VARCHAR(20) DEFAULT 'Not Working' NOT NULL CHECK (status IN ('Working', 'Not Working')),

    PRIMARY KEY (task_id, user_id)
);

CREATE INDEX idx_task_participants_user
ON task_participants (user_id);

CREATE TABLE attachments (
    id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    task_id BIGINT NOT NULL REFERENCES tasks(id) ON DELETE CASCADE,
    file_name TEXT NOT NULL,
    file_description TEXT,
    file_size BIGINT NOT NULL CHECK (file_size BETWEEN 1 AND 20000000),
    mime_type VARCHAR(255) NOT NULL,
    storage_key TEXT NOT NULL UNIQUE,
    uploaded_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP
);