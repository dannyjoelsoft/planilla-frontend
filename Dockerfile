FROM node:20-alpine
WORKDIR /app
COPY package.json package-lock.json* ./
RUN npm install
COPY . .
# Next.js resuelve los rewrites de /api en tiempo de build, por eso API_URL es un build-arg.
ARG API_URL=http://backend:3001
ENV API_URL=${API_URL}
RUN npm run build
EXPOSE 3000
CMD ["npm", "start"]
