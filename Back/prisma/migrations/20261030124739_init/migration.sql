/*
  Warnings:

  - You are about to drop the `contato` table. If the table is not empty, all the data it contains will be lost.

*/
-- DropTable
DROP TABLE `contato`;

-- CreateTable
CREATE TABLE `Checkin` (
    `id` INTEGER NOT NULL AUTO_INCREMENT,
    `data` DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3),
    `dia` DATE NOT NULL,
    `pacienteId` INTEGER NOT NULL,

    UNIQUE INDEX `Checkin_pacienteId_dia_key`(`pacienteId`, `dia`),
    PRIMARY KEY (`id`)
) DEFAULT CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;

-- AddForeignKey
ALTER TABLE `Checkin` ADD CONSTRAINT `Checkin_pacienteId_fkey` FOREIGN KEY (`pacienteId`) REFERENCES `Paciente`(`id`) ON DELETE CASCADE ON UPDATE CASCADE;
