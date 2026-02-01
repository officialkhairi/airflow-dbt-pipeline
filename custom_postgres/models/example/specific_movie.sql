{% set film_title = 'The Dark Knight' %}


SELECT * 
FROM {{ ref('films')}}
WHERE title = '{{ film_title }}'