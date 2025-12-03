<script setup>
import { ref, onMounted } from "vue";
import { getAllMovies } from "@/api/api";

const movies = ref([]);
const isLoading = ref(true);
const error = ref(null);

// Normalisera arrays
const normalizeArray = (input) => {
  if (Array.isArray(input)) return input;
  if (typeof input === "string") return input.split(",").map((v) => v.trim());
  return [];
};

const getImageUrl = (path) =>
  path ? `http://localhost:3000${path}` : "";

onMounted(async () => {
  try {
    const res = await getAllMovies();
    movies.value = res.data.map((movie) => ({
      ...movie,
      genres: normalizeArray(movie.genres),
      actors: normalizeArray(movie.actors),
      actorsBirthYear: normalizeArray(movie.actorsBirthYear),
    }));
  } catch (err) {
    error.value = err?.response?.data?.error || err.message;
  } finally {
    isLoading.value = false;
  }
});
</script>

<template>
  <div class="page-container">
    <h1>All Movies</h1>

    <div v-if="isLoading">⏳ Loading movies...</div>
    <div v-if="error" class="error">{{ error }}</div>

    <div class="movie-grid" v-if="movies.length">
      <div class="movie-card" v-for="movie in movies" :key="movie.movieId">
        <RouterLink :to="`/movie/${movie.movieId}`">
          <div class="image-wrapper">
            <img
              v-if="movie.imageUrl"
              :src="getImageUrl(movie.imageUrl)"
              :alt="movie.title"
              class="movie-image"
            />
          </div>

          <h3>{{ movie.title }} ({{ movie.releaseYear }})</h3>

          <p><strong>Genres:</strong> {{ movie.genres.join(", ") }}</p>

          <p>
            <strong>Director:</strong>
            {{ movie.directorName }}
            <span v-if="movie.directorBirthYear">
              ({{ movie.directorBirthYear }})
            </span>
          </p>

          <p><strong>Actors:</strong>
            <span v-if="movie.actors.length">
              <span 
                v-for="(actor, index) in movie.actors" 
                :key="index"
              >
                {{ actor }}
                <span v-if="movie.actorsBirthYear[index]">
                  ({{ movie.actorsBirthYear[index] }})
                </span>
                <span v-if="index < movie.actors.length - 1">, </span>
              </span>
            </span>
            <span v-else>N/A</span>
          </p>

          <p><strong>Description:</strong> {{ movie.description }}</p>
        </RouterLink>
      </div>
    </div>
  </div>
</template>

<style scoped>
/* IDENTISK STIL SOM TOP MOVIES */

.page-container {
  max-width: 100%;
  margin: 100px auto 40px;
  padding: 0 40px;
  display: flex;
  flex-direction: column;
}

h1 {
  color: #ffffff;
  margin-bottom: 30px;
}

.movie-grid {
  width: 100%;
  max-width: 1400px;
  display: grid;
  grid-template-columns: repeat(auto-fit, minmax(260px, 1fr));
  justify-content: center;
  gap: 24px;
  margin-top: 20px;
}

.movie-card {
  background-color: #f9f9f9;
  border-radius: 8px;
  padding: 16px;
  box-shadow: 0 4px 8px rgba(0, 0, 0, 0.1);
  transition: transform 0.3s ease;
  display: flex;
  flex-direction: column;
}

.movie-card:hover .movie-image {
  transform: scale(1.05);
  filter: brightness(1.15);
}

.image-wrapper {
  width: 100%;
  position: relative;
}

.movie-image {
  width: 100%;
  object-fit: cover;
  border-radius: 8px 8px 0 0;
  transition: transform 0.3s ease, filter 0.3s ease;
}

h3 {
  margin: 10px 0 6px;
  font-size: 18px;
  color: #333;
}

p {
  margin: 4px 0;
  color: #555;
  font-size: 14px;
}

.error {
  color: red;
}
</style>
