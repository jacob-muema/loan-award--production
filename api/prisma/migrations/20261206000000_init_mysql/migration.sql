-- CreateTable
CREATE TABLE `users` (
    `id` INTEGER NOT NULL AUTO_INCREMENT,
    `name` VARCHAR(191) NOT NULL,
    `email` VARCHAR(191) NOT NULL,
    `password_hash` VARCHAR(191) NOT NULL,
    `role` ENUM('SUPER_ADMIN', 'DATA_ENTRY_CLERK', 'VALIDATOR', 'FINAL_VALIDATOR') NOT NULL,
    `is_active` BOOLEAN NOT NULL DEFAULT true,
    `created_by_id` INTEGER NULL,
    `created_at` DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3),
    `updated_at` DATETIME(3) NOT NULL,

    UNIQUE INDEX `users_email_key`(`email`),
    PRIMARY KEY (`id`)
) DEFAULT CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;

-- CreateTable
CREATE TABLE `loan_award_letters` (
    `id` INTEGER NOT NULL AUTO_INCREMENT,
    `tracking_code` VARCHAR(191) NOT NULL,
    `title` VARCHAR(255) NULL,
    `status` ENUM('PENDING_DATA_ENTRY', 'PENDING_VALIDATION', 'PENDING_FINAL_VALIDATION', 'VALIDATED', 'REJECTED') NOT NULL DEFAULT 'PENDING_DATA_ENTRY',
    `validation_mode` ENUM('DUAL_ENTRY_AUTO_MATCH', 'THIRD_VALIDATOR_RESOLVED') NULL,
    `uploaded_by_id` INTEGER NULL,
    `document_path` VARCHAR(512) NULL,
    `document_name` VARCHAR(512) NULL,
    `document_mime_type` VARCHAR(120) NULL,
    `final_borrower_name` VARCHAR(255) NULL,
    `final_vendor` VARCHAR(255) NULL,
    `final_award_date` DATE NULL,
    `final_total_amount` DECIMAL(14, 2) NULL,
    `final_validator_id` INTEGER NULL,
    `final_validator_notes` TEXT NULL,
    `validated_at` DATETIME(3) NULL,
    `created_at` DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3),
    `updated_at` DATETIME(3) NOT NULL,

    UNIQUE INDEX `loan_award_letters_tracking_code_key`(`tracking_code`),
    INDEX `loan_award_letters_status_idx`(`status`),
    PRIMARY KEY (`id`)
) DEFAULT CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;

-- CreateTable
CREATE TABLE `letter_entries` (
    `id` INTEGER NOT NULL AUTO_INCREMENT,
    `letter_id` INTEGER NOT NULL,
    `pass_number` INTEGER NOT NULL,
    `entered_by_id` INTEGER NOT NULL,
    `borrower_full_name` VARCHAR(255) NOT NULL,
    `vendor` VARCHAR(255) NOT NULL,
    `award_date` DATE NOT NULL,
    `total_amount` DECIMAL(14, 2) NOT NULL,
    `created_at` DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3),

    INDEX `letter_entries_entered_by_id_idx`(`entered_by_id`),
    UNIQUE INDEX `letter_entries_letter_id_pass_number_key`(`letter_id`, `pass_number`),
    PRIMARY KEY (`id`)
) DEFAULT CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;

-- CreateTable
CREATE TABLE `validation_logs` (
    `id` INTEGER NOT NULL AUTO_INCREMENT,
    `letter_id` INTEGER NOT NULL,
    `actor_id` INTEGER NOT NULL,
    `action` VARCHAR(191) NOT NULL,
    `details` JSON NULL,
    `created_at` DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3),

    INDEX `validation_logs_letter_id_idx`(`letter_id`),
    PRIMARY KEY (`id`)
) DEFAULT CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;

-- AddForeignKey
ALTER TABLE `users` ADD CONSTRAINT `users_created_by_id_fkey` FOREIGN KEY (`created_by_id`) REFERENCES `users`(`id`) ON DELETE SET NULL ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE `loan_award_letters` ADD CONSTRAINT `loan_award_letters_uploaded_by_id_fkey` FOREIGN KEY (`uploaded_by_id`) REFERENCES `users`(`id`) ON DELETE SET NULL ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE `loan_award_letters` ADD CONSTRAINT `loan_award_letters_final_validator_id_fkey` FOREIGN KEY (`final_validator_id`) REFERENCES `users`(`id`) ON DELETE SET NULL ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE `letter_entries` ADD CONSTRAINT `letter_entries_letter_id_fkey` FOREIGN KEY (`letter_id`) REFERENCES `loan_award_letters`(`id`) ON DELETE CASCADE ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE `letter_entries` ADD CONSTRAINT `letter_entries_entered_by_id_fkey` FOREIGN KEY (`entered_by_id`) REFERENCES `users`(`id`) ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE `validation_logs` ADD CONSTRAINT `validation_logs_letter_id_fkey` FOREIGN KEY (`letter_id`) REFERENCES `loan_award_letters`(`id`) ON DELETE CASCADE ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE `validation_logs` ADD CONSTRAINT `validation_logs_actor_id_fkey` FOREIGN KEY (`actor_id`) REFERENCES `users`(`id`) ON DELETE RESTRICT ON UPDATE CASCADE;
