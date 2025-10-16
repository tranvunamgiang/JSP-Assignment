package com.t2404e.ntfproject.repository;

import com.t2404e.ntfproject.entity.NftEntity;

import java.util.List;

public interface NftRepository {
    NftEntity save(NftEntity nftEntity);
    NftEntity findById(long id);
    List<NftEntity> findAll();
    boolean delete(long id);
    void update(long id ,NftEntity nftEntity);
}
