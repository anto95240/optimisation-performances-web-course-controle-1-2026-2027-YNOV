<?php

namespace App\Repository;

use App\Entity\Galaxy;
use Doctrine\Bundle\DoctrineBundle\Repository\ServiceEntityRepository;
use Doctrine\Persistence\ManagerRegistry;

/**
 * @extends ServiceEntityRepository<Galaxy>
 */
class GalaxyRepository extends ServiceEntityRepository
{
    public function __construct(ManagerRegistry $registry)
    {
        parent::__construct($registry, Galaxy::class);
    }

    /**
     * Une seule requête pour toute la page /carousel (remplace ~164 requêtes).
     *
     * @return array<int, array{galaxy_id: string, title: string, description: string, filename_disk: string}>
     */
    public function findCarouselRows(): array
    {
        return $this->getEntityManager()->getConnection()->fetchAllAssociative(<<<'SQL'
            SELECT g.id AS galaxy_id, g.title, g.description, df.filename_disk
            FROM galaxy g
            JOIN modeles_files mf ON mf.modeles_id = g.modele
            JOIN directus_files df ON df.id = mf.directus_files_id
            WHERE g.status = 'published'
            ORDER BY g.sort NULLS LAST, g.id, mf.id::int
            SQL);
    }
}
